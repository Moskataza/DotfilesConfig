#!/usr/bin/env bash
# Declarative background auto-sync engine for agy-gdrive.
# Enforces explicit directory ownership via sync-routes.tsv:
#   - sync-repo : Local -> Drive one-way (rclone sync on docs/repo & src/<cat>, copyto CODEBASE_FACTS.md)
#   - copy-push : Local -> Drive additive copy (never deletes remote)
#   - copy-pull : Drive -> Local additive pull (Web owns, local read-only mirror)
#   - bisync    : Two-way rclone bisync for explicitly opted-in shared folders

GDRIVE_AUTOSYNC_CONFIG="${GDRIVE_AUTOSYNC_CONFIG:-$GDRIVE_LIB_HOME/config/sync-routes.tsv}"
GDRIVE_AUTOSYNC_STATE="${GDRIVE_AUTOSYNC_STATE:-${XDG_CACHE_HOME:-$HOME/.cache}/agy-gdrive/autosync}"
GDRIVE_SYSTEMD_DIR="${GDRIVE_SYSTEMD_DIR:-$HOME/.config/systemd/user}"

AUTOSYNC_SECRET_EXCLUDES=(
  --exclude ".git/**"
  --exclude "node_modules/**"
  --exclude "__pycache__/**"
  --exclude ".venv/**"
  --exclude ".env"
  --exclude ".env.*"
  --exclude "*.pem"
  --exclude "*.key"
  --exclude "*id_rsa*"
  --exclude "*id_ed25519*"
  --exclude "rclone.conf"
  --exclude "hosts.yml"
  --exclude ".npmrc"
  --exclude "settings.local.json"
)

validate_autosync_mode() {
  local mode="$1"
  [[ "$mode" =~ ^(sync-repo|copy-push|copy-pull|bisync)$ ]] \
    || die "invalid autosync mode '$mode' (expected: sync-repo, copy-push, copy-pull, or bisync)"
}

autosync_ensure_config() {
  mkdir -p "$(dirname "$GDRIVE_AUTOSYNC_CONFIG")" "$GDRIVE_AUTOSYNC_STATE"
  if [[ ! -f "$GDRIVE_AUTOSYNC_CONFIG" ]]; then
    cat <<'EOF' > "$GDRIVE_AUTOSYNC_CONFIG"
# agy-gdrive declarative auto-sync routes (tab-separated)
# Columns: project	mode	local_path	remote_rel	category	includes
# Modes:
#   sync-repo  Local owns (rclone sync docs/repo & src/<category>, copyto CODEBASE_FACTS.md)
#   copy-push  Local owns additive (rclone copy local -> ai-drive:<remote_rel>)
#   copy-pull  Web/Drive owns (rclone copy ai-drive:<remote_rel> -> local)
#   bisync     Shared two-way (rclone bisync with --conflict-resolve newer --conflict-loser num)
EOF
  fi
}

autosync_route_key() {
  printf '%s' "$1" | tr '/: ' '___' | tr -cd 'a-zA-Z0-9_-'
}

# Stage a sync-repo payload into a temp dir (no FUSE mount required), compare fingerprint, and sync via rclone.
autosync_exec_sync_repo() {
  local project="$1"
  local local_path="$2"
  local category="$3"
  local includes_csv="$4"
  local force="$5"

  [[ -d "$local_path" ]] || { echo "autosync: WARN skip missing local repo: $local_path" >&2; return 1; }
  local abs_repo
  abs_repo="$(cd "$local_path" && pwd)"

  local stage
  stage="$(mktemp -d)"
  mkdir -p "$stage/docs/repo" "$stage/src/$category"

  local tmp_docs tmp_src tmp_skip
  tmp_docs="$(mktemp)"
  tmp_src="$(mktemp)"
  tmp_skip="$(mktemp)"

  local max_bytes=$((256 * 1024))
  local doc_file
  for doc_file in README.md AGENTS.md CLAUDE.md; do
    if [[ -f "$abs_repo/$doc_file" || -L "$abs_repo/$doc_file" ]]; then
      sync_repo_copy_one "$abs_repo" "$doc_file" "$stage/docs/repo" "$max_bytes" "$tmp_docs" "$tmp_skip" "docs/repo"
    fi
  done
  if [[ -d "$abs_repo/docs" && ! -L "$abs_repo/docs" ]]; then
    local f rel
    while IFS= read -r f; do
      rel="${f#"$abs_repo"/}"
      sync_repo_copy_one "$abs_repo" "$rel" "$stage/docs/repo" "$max_bytes" "$tmp_docs" "$tmp_skip" "docs/repo"
    done < <(find "$abs_repo/docs" -maxdepth 2 -type f -name '*.md' | LC_ALL=C sort)
  fi

  if [[ -n "$includes_csv" && "$includes_csv" != "-" ]]; then
    local IFS=',' inc inc_full f rel
    local -a inc_arr=()
    read -r -a inc_arr <<< "$includes_csv"
    for inc in "${inc_arr[@]}"; do
      [[ -n "$inc" ]] || continue
      validate_rel_path "$inc"
      inc="${inc#./}"
      inc="${inc%/}"
      inc_full="$abs_repo/$inc"
      [[ -e "$inc_full" || -L "$inc_full" ]] || continue
      if [[ -d "$inc_full" && ! -L "$inc_full" ]]; then
        while IFS= read -r f; do
          rel="${f#"$abs_repo"/}"
          sync_repo_copy_one "$abs_repo" "$rel" "$stage/src/$category" "$max_bytes" "$tmp_src" "$tmp_skip" "src/$category"
        done < <(find "$inc_full" \( -name .git -o -name node_modules -o -name __pycache__ -o -name .venv \) -prune -o \( -type f -o -type l \) -print | LC_ALL=C sort)
      else
        sync_repo_copy_one "$abs_repo" "$inc" "$stage/src/$category" "$max_bytes" "$tmp_src" "$tmp_skip" "src/$category"
      fi
    done
  fi

  local git_branch="none" git_commit="none" git_dirty="unknown"
  if git -C "$abs_repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git_branch="$(git -C "$abs_repo" rev-parse --abbrev-ref HEAD 2>/dev/null || echo detached)"
    git_commit="$(git -C "$abs_repo" rev-parse --short=12 HEAD 2>/dev/null || echo unborn)"
    if [[ -n "$(git -C "$abs_repo" status --porcelain 2>/dev/null)" ]]; then
      git_dirty="true"
    else
      git_dirty="false"
    fi
  fi

  local tree_lines
  tree_lines="$(
    cd "$abs_repo" && find . -mindepth 1 -maxdepth 2 \
      \( -name .git -o -name node_modules -o -name __pycache__ -o -name .venv -o -name dist -o -name build \) -prune \
      -o -print \
      | sed 's|^\./||' | LC_ALL=C sort | head -n 80
  )"

  # Compute deterministic fingerprint over staged files + repo tree + commit/dirty state
  local fp_file="$GDRIVE_AUTOSYNC_STATE/fp_$(autosync_route_key "${project}_${category}").sha256"
  local cur_fp prev_fp=""
  cur_fp="$(
    {
      printf 'repo=%s\nbranch=%s\ncommit=%s\ndirty=%s\n' "$abs_repo" "$git_branch" "$git_commit" "$git_dirty"
      printf '%s\n' "$tree_lines"
      (cd "$stage" && find docs/repo "src/$category" -type f | LC_ALL=C sort | while IFS= read -r sf; do
        sha256sum "$sf"
      done)
    } | sha256sum | awk '{print $1}'
  )"
  [[ -f "$fp_file" ]] && prev_fp="$(cat "$fp_file")"

  if (( force == 0 )) && [[ "$cur_fp" == "$prev_fp" ]]; then
    rm -rf "$stage" "$tmp_docs" "$tmp_src" "$tmp_skip"
    echo "autosync: unchanged (skipped) [$project] sync-repo ($category)"
    return 0
  fi

  local today now_iso synced_docs_block synced_src_block skipped_block facts_content
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  synced_docs_block="$( [[ -s "$tmp_docs" ]] && cat "$tmp_docs" || printf -- '- (none)\n' )"
  synced_src_block="$( [[ -s "$tmp_src" ]] && cat "$tmp_src" || printf -- '- (none)\n' )"
  skipped_block="$( [[ -s "$tmp_skip" ]] && cat "$tmp_skip" || printf -- '- (none)\n' )"
  rm -f "$tmp_docs" "$tmp_src" "$tmp_skip"

  facts_content="---
project: $project
kind: codebase_facts
source_repo: $abs_repo
source_branch: $git_branch
source_commit: $git_commit
source_dirty: $git_dirty
category: $category
synced_at: $now_iso
updated: $today
---

# Codebase Ground-Truth Snapshot: $project

> Auto-synced one-way from local production repository by \`gdrive-lib autosync\`. Do not edit Drive copies directly.

## Repository Metadata
- **Local path**: \`$abs_repo\`
- **Git branch**: \`$git_branch\`
- **Git commit**: \`$git_commit\` (dirty: \`$git_dirty\`)
- **Synced at**: \`$now_iso\`
- **Source category**: \`src/$category/\`

## Top-Level Structure (depth <= 2)
\`\`\`text
${tree_lines}
\`\`\`

## Synced Docs (\`docs/repo/\`)
${synced_docs_block}

## Synced Source Files (\`src/$category/\`)
${synced_src_block}

## Skipped by Boundary Guard
${skipped_block}"

  atomic_write_file "$stage/docs/CODEBASE_FACTS.md" "$facts_content"$'\n'

  rclone_safe sync "$stage/docs/repo" "${GDRIVE_ALIAS}:03_projects/${project}/docs/repo"
  rclone_safe sync "$stage/src/$category" "${GDRIVE_ALIAS}:03_projects/${project}/src/${category}"
  rclone_safe copyto "$stage/docs/CODEBASE_FACTS.md" "${GDRIVE_ALIAS}:03_projects/${project}/docs/CODEBASE_FACTS.md"

  printf '%s\n' "$cur_fp" > "$fp_file"
  rm -rf "$stage"
  echo "autosync: synced [$project] sync-repo ($category, commit=$git_commit)"
}

autosync_exec_copy_push() {
  local project="$1"
  local local_path="$2"
  local remote_rel="$3"
  [[ -e "$local_path" ]] || { echo "autosync: WARN skip missing local path: $local_path" >&2; return 1; }
  validate_rel_path "$remote_rel"
  rclone_safe copy "${AUTOSYNC_SECRET_EXCLUDES[@]}" "$local_path" "${GDRIVE_ALIAS}:${remote_rel}"
  echo "autosync: copy-push [$project] $local_path -> ${GDRIVE_ALIAS}:${remote_rel}"
}

autosync_exec_copy_pull() {
  local project="$1"
  local local_path="$2"
  local remote_rel="$3"
  validate_rel_path "$remote_rel"
  mkdir -p "$local_path"
  rclone_safe copy "${GDRIVE_ALIAS}:${remote_rel}" "$local_path"
  echo "autosync: copy-pull [$project] ${GDRIVE_ALIAS}:${remote_rel} -> $local_path"
}

autosync_exec_bisync() {
  local project="$1"
  local local_path="$2"
  local remote_rel="$3"
  validate_rel_path "$remote_rel"
  mkdir -p "$local_path"
  local marker="$GDRIVE_AUTOSYNC_STATE/bisync_$(autosync_route_key "${project}_${remote_rel}").init"
  local -a extra=()
  if [[ ! -f "$marker" ]]; then
    extra+=(--resync)
  fi
  rclone bisync "${RCLONE_SAFE_FLAGS[@]}" "${AUTOSYNC_SECRET_EXCLUDES[@]}" \
    --conflict-resolve newer --conflict-loser num --resilient --recover \
    "${extra[@]+"${extra[@]}"}" \
    "$local_path" "${GDRIVE_ALIAS}:${remote_rel}"
  date -u +%Y-%m-%dT%H:%M:%SZ > "$marker"
  echo "autosync: bisync [$project] $local_path <-> ${GDRIVE_ALIAS}:${remote_rel}"
}

cmd_autosync_add() {
  local project="${1:-}"
  [[ -n "$project" ]] || die "usage: gdrive-lib autosync add <project> --mode <sync-repo|copy-push|copy-pull|bisync> --local <path> [--remote <rel>] [--category <code>] [--include <csv>]"
  shift
  validate_slug "$project"

  local mode="" local_path="" remote_rel="" category="code" includes="-"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --mode) mode="$2"; shift 2 ;;
      --local) local_path="$2"; shift 2 ;;
      --remote) remote_rel="$2"; shift 2 ;;
      --category) category="$2"; shift 2 ;;
      --include)
        if [[ "$includes" == "-" ]]; then
          includes="$2"
        else
          includes="${includes},$2"
        fi
        shift 2
        ;;
      *) die "autosync add: unknown option: $1" ;;
    esac
  done

  [[ -n "$mode" ]] || die "autosync add requires --mode"
  [[ -n "$local_path" ]] || die "autosync add requires --local <path>"
  validate_autosync_mode "$mode"
  validate_slug "$category"

  if [[ "$mode" == "sync-repo" ]]; then
    remote_rel="03_projects/${project}"
  else
    [[ -n "$remote_rel" ]] || die "autosync add ($mode) requires --remote <rel-path>"
    validate_rel_path "$remote_rel"
  fi

  autosync_ensure_config
  local tmp
  tmp="$(mktemp)"
  awk -F'\t' -v p="$project" -v m="$mode" -v r="$remote_rel" -v c="$category" '
    /^#/ || NF == 0 { print; next }
    !($1 == p && $2 == m && $4 == r && $5 == c) { print }
  ' "$GDRIVE_AUTOSYNC_CONFIG" > "$tmp"
  printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$project" "$mode" "$local_path" "$remote_rel" "$category" "$includes" >> "$tmp"
  mv "$tmp" "$GDRIVE_AUTOSYNC_CONFIG"
  echo "autosync: registered route [$project] mode=$mode local=$local_path remote=$remote_rel category=$category"
}

cmd_autosync_list() {
  autosync_ensure_config
  echo "| Project | Mode | Local Path | Remote Path | Category | Includes |"
  echo "| :--- | :--- | :--- | :--- | :--- | :--- |"
  awk -F'\t' '
    /^#/ || NF == 0 { next }
    { printf "| %s | %s | %s | %s | %s | %s |\n", $1, $2, $3, $4, $5, $6 }
  ' "$GDRIVE_AUTOSYNC_CONFIG"
}

cmd_autosync_remove() {
  local project="${1:-}"
  [[ -n "$project" ]] || die "usage: gdrive-lib autosync remove <project> [--mode <mode>]"
  shift
  validate_slug "$project"
  local mode=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --mode) mode="$2"; shift 2 ;;
      *) die "autosync remove: unknown option: $1" ;;
    esac
  done
  autosync_ensure_config
  local tmp
  tmp="$(mktemp)"
  awk -F'\t' -v p="$project" -v m="$mode" '
    /^#/ || NF == 0 { print; next }
    $1 == p && (m == "" || $2 == m) { next }
    { print }
  ' "$GDRIVE_AUTOSYNC_CONFIG" > "$tmp"
  mv "$tmp" "$GDRIVE_AUTOSYNC_CONFIG"
  echo "autosync: removed route(s) for project=$project${mode:+ mode=$mode}"
}

cmd_autosync_run() {
  local force=0 only_project=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --force) force=1; shift ;;
      --project) only_project="$2"; shift 2 ;;
      *) die "autosync run: unknown option: $1" ;;
    esac
  done

  require_alias
  autosync_ensure_config

  local lockfile="$GDRIVE_AUTOSYNC_STATE/autosync.lock"
  exec 9>"$lockfile"
  if ! flock -n 9; then
    echo "autosync: another sync run is already active (skipped)"
    return 0
  fi

  local ran=0 failed=0
  local project mode local_path remote_rel category includes
  while IFS=$'\t' read -r project mode local_path remote_rel category includes; do
    [[ -z "$project" || "$project" == \#* ]] && continue
    if [[ -n "$only_project" && "$project" != "$only_project" ]]; then
      continue
    fi
    ran=$((ran + 1))
    case "$mode" in
      sync-repo)
        autosync_exec_sync_repo "$project" "$local_path" "${category:-code}" "${includes:--}" "$force" || failed=$((failed + 1))
        ;;
      copy-push)
        autosync_exec_copy_push "$project" "$local_path" "$remote_rel" || failed=$((failed + 1))
        ;;
      copy-pull)
        autosync_exec_copy_pull "$project" "$local_path" "$remote_rel" || failed=$((failed + 1))
        ;;
      bisync)
        autosync_exec_bisync "$project" "$local_path" "$remote_rel" || failed=$((failed + 1))
        ;;
      *)
        echo "autosync: WARN unknown mode '$mode' for project '$project'" >&2
        failed=$((failed + 1))
        ;;
    esac
  done < "$GDRIVE_AUTOSYNC_CONFIG"

  local now_iso
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf 'last_run=%s\nroutes=%d\nfailed=%d\n' "$now_iso" "$ran" "$failed" > "$GDRIVE_AUTOSYNC_STATE/last-status.env"

  if (( failed > 0 )); then
    die "autosync finished with $failed failed route(s) out of $ran"
  fi
  echo "autosync: completed $ran route(s) at $now_iso"
}

cmd_autosync_install() {
  local interval="5m"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --interval) interval="$2"; shift 2 ;;
      *) die "autosync install: unknown option: $1" ;;
    esac
  done

  command -v systemctl >/dev/null 2>&1 || die "systemctl not found"
  mkdir -p "$GDRIVE_SYSTEMD_DIR"

  cat <<EOF > "$GDRIVE_SYSTEMD_DIR/agy-gdrive-autosync.service"
[Unit]
Description=agy-gdrive automatic Google Drive workspace sync
After=network-online.target

[Service]
Type=oneshot
ExecStart=$GDRIVE_LIB_HOME/bin/gdrive-lib autosync run
Nice=10
EOF

  cat <<EOF > "$GDRIVE_SYSTEMD_DIR/agy-gdrive-autosync.timer"
[Unit]
Description=Periodic agy-gdrive automatic sync timer

[Timer]
OnBootSec=1m
OnUnitActiveSec=$interval
Persistent=true

[Install]
WantedBy=timers.target
EOF

  systemctl --user daemon-reload
  systemctl --user enable --now agy-gdrive-autosync.timer
  echo "autosync: installed & enabled systemd user timer (interval=$interval)"
}

cmd_autosync_uninstall() {
  if command -v systemctl >/dev/null 2>&1; then
    systemctl --user disable --now agy-gdrive-autosync.timer 2>/dev/null || true
  fi
  rm -f "$GDRIVE_SYSTEMD_DIR/agy-gdrive-autosync.timer" "$GDRIVE_SYSTEMD_DIR/agy-gdrive-autosync.service"
  if command -v systemctl >/dev/null 2>&1; then
    systemctl --user daemon-reload 2>/dev/null || true
  fi
  echo "autosync: uninstalled systemd user timer"
}

cmd_autosync_status() {
  autosync_ensure_config
  echo "Config: $GDRIVE_AUTOSYNC_CONFIG"
  cmd_autosync_list
  if [[ -f "$GDRIVE_AUTOSYNC_STATE/last-status.env" ]]; then
    echo "Last run:"
    sed 's/^/  /' "$GDRIVE_AUTOSYNC_STATE/last-status.env"
  else
    echo "Last run: never"
  fi
  if command -v systemctl >/dev/null 2>&1; then
    if systemctl --user is-active agy-gdrive-autosync.timer >/dev/null 2>&1; then
      echo "Timer: active (agy-gdrive-autosync.timer)"
    else
      echo "Timer: inactive (run 'gdrive-lib autosync install' to enable)"
    fi
  fi
}

cmd_autosync_policy() {
  local project="${1:-}"
  [[ -n "$project" ]] || die "usage: gdrive-lib autosync policy <project>"
  validate_slug "$project"
  require_alias
  autosync_ensure_config

  local today now_iso rows="" p m l r c inc owner web_perm local_perm
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  while IFS=$'\t' read -r p m l r c inc; do
    [[ -z "$p" || "$p" == \#* ]] && continue
    [[ "$p" == "$project" ]] || continue
    case "$m" in
      sync-repo)
        owner="Local"
        web_perm="Read-only"
        local_perm="Read-write (source of truth)"
        rows+="| \`docs/CODEBASE_FACTS.md\`, \`docs/repo/\`, \`src/${c:-code}/\` | $owner | $web_perm | $local_perm | \`sync-repo\` (one-way \`rclone sync\`) |"$'\n'
        ;;
      copy-push)
        owner="Local"
        web_perm="Read-only (additive)"
        local_perm="Read-write"
        rows+="| \`${r#03_projects/$project/}\` | $owner | $web_perm | $local_perm | \`copy-push\` (one-way \`rclone copy\`) |"$'\n'
        ;;
      copy-pull)
        owner="Web / Drive"
        web_perm="Read-write (source of truth)"
        local_perm="Read-only local mirror"
        rows+="| \`${r#03_projects/$project/}\` | $owner | $web_perm | $local_perm | \`copy-pull\` (one-way \`rclone copy\`) |"$'\n'
        ;;
      bisync)
        owner="Shared"
        web_perm="Read-write"
        local_perm="Read-write"
        rows+="| \`${r#03_projects/$project/}\` | $owner | $web_perm | $local_perm | \`bisync\` (two-way, newer wins, loser numbered) |"$'\n'
        ;;
    esac
  done < "$GDRIVE_AUTOSYNC_CONFIG"

  if [[ -z "$rows" ]]; then
    rows="| \`(no auto-sync routes)\` | Web / Drive | Read-write | Manual | none |"$'\n'
  fi

  local tmp_policy
  tmp_policy="$(mktemp)"
  cat <<EOF > "$tmp_policy"
---
project: $project
kind: sync_policy
updated: $today
updated_at: $now_iso
---

# Sync & Permission Policy: $project

> Single source of truth for directory ownership and write permissions. Managed by local \`agy-gdrive\` (\`gdrive-lib autosync set-access\`). Gemini Web MUST obey the **Web Permission** column below.

| Project Path | Owner | Web Permission | Local Permission | Sync Mode |
| :--- | :--- | :--- | :--- | :--- |
${rows}| \`CONTEXT.md\`, \`TASKS.md\`, \`states/<acc>.md\` | Shared (Relay) | Read-write (via handoff protocol) | Read-write | Manual / Drive native |
| \`logs/\`, \`refs/\` | Append-only | Append-only | Read-write | Drive native |

## Rules for Gemini Web
- Never edit any path marked **Read-only** for Web. Propose changes in \`outputs/\` or \`logs/\` instead.
- If you need write permission changed for a path, tell the local \`agy-gdrive\` agent in plain language (e.g., "把 $project 的 src/writing 改成双向同步" or "把 $project 的 src/code 锁成只读").
EOF
  rclone_safe copyto "$tmp_policy" "${GDRIVE_ALIAS}:03_projects/${project}/docs/SYNC_POLICY.md"
  rm -f "$tmp_policy"
  echo "autosync: updated policy -> ${GDRIVE_ALIAS}:03_projects/${project}/docs/SYNC_POLICY.md"
}

cmd_autosync_set_access() {
  local project="${1:-}"
  [[ -n "$project" ]] || die "usage: gdrive-lib autosync set-access <project> --path <subdir> --owner <local|web|shared|locked> [--local <path>] [--category <code>] [--include <csv>]"
  shift
  validate_slug "$project"

  local subdir="" owner="" local_path="" category="code" includes="-"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --path|--remote) subdir="$2"; shift 2 ;;
      --owner) owner="$2"; shift 2 ;;
      --local) local_path="$2"; shift 2 ;;
      --category) category="$2"; shift 2 ;;
      --include)
        if [[ "$includes" == "-" ]]; then includes="$2"; else includes="${includes},$2"; fi
        shift 2
        ;;
      *) die "autosync set-access: unknown option: $1" ;;
    esac
  done

  [[ -n "$owner" ]] || die "autosync set-access requires --owner <local|web|shared|locked>"
  [[ "$owner" =~ ^(local|web|shared|locked)$ ]] || die "invalid --owner '$owner' (expected: local, web, shared, or locked)"

  subdir="${subdir#03_projects/$project/}"
  subdir="${subdir#/}"
  subdir="${subdir%/}"
  [[ -n "$subdir" ]] || die "autosync set-access requires --path <subdir> (e.g., outputs, src/writing, src/code)"
  local full_remote="03_projects/${project}/${subdir}"
  validate_rel_path "$full_remote"

  autosync_ensure_config
  # Remove any existing route targeting this exact project + remote_rel first (idempotent transition)
  local tmp
  tmp="$(mktemp)"
  awk -F'\t' -v p="$project" -v r="$full_remote" '
    /^#/ || NF == 0 { print; next }
    !($1 == p && $4 == r) { print }
  ' "$GDRIVE_AUTOSYNC_CONFIG" > "$tmp"
  mv "$tmp" "$GDRIVE_AUTOSYNC_CONFIG"

  local default_mirror="$GDRIVE_LIB_HOME/local-mirror/${project}/${subdir}"
  case "$owner" in
    local)
      [[ -n "$local_path" ]] || local_path="$default_mirror"
      if [[ "$subdir" == "src/code" || "$subdir" == "." ]]; then
        cmd_autosync_add "$project" --mode sync-repo --local "$local_path" --category "$category" --include "$includes"
      else
        cmd_autosync_add "$project" --mode copy-push --local "$local_path" --remote "$full_remote" --category "$category"
      fi
      ;;
    web)
      [[ -n "$local_path" ]] || local_path="$default_mirror"
      cmd_autosync_add "$project" --mode copy-pull --local "$local_path" --remote "$full_remote" --category "$category"
      ;;
    shared)
      [[ -n "$local_path" ]] || local_path="$default_mirror"
      cmd_autosync_add "$project" --mode bisync --local "$local_path" --remote "$full_remote" --category "$category"
      ;;
    locked)
      echo "autosync: removed auto-sync route for [$project] $full_remote (locked/manual)"
      ;;
  esac

  cmd_autosync_policy "$project"
}

cmd_autosync() {
  local sub="${1:-status}"
  shift || true
  case "$sub" in
    add) cmd_autosync_add "$@" ;;
    list) cmd_autosync_list "$@" ;;
    remove) cmd_autosync_remove "$@" ;;
    run) cmd_autosync_run "$@" ;;
    policy) cmd_autosync_policy "$@" ;;
    set-access) cmd_autosync_set_access "$@" ;;
    install) cmd_autosync_install "$@" ;;
    uninstall) cmd_autosync_uninstall "$@" ;;
    status) cmd_autosync_status "$@" ;;
    help|-h|--help)
      cat <<EOF
Usage: gdrive-lib autosync <subcommand> [args]

Subcommands:
  add        <project> --mode <sync-repo|copy-push|copy-pull|bisync> --local <path> [--remote <rel>] [--category <code>] [--include <csv>]
  set-access <project> --path <subdir> --owner <local|web|shared|locked> [--local <path>] [--category <code>] [--include <csv>]
  policy     <project>                        Render and upload 03_projects/<project>/docs/SYNC_POLICY.md
  list       Show configured sync routes and ownership modes
  remove     <project> [--mode <mode>]
  run        [--force] [--project <project>]  Execute all registered routes now (flock-guarded)
  install    [--interval 5m]                  Install and enable systemd --user background timer
  status     Show routes, last run result, and timer state
  uninstall  Disable and remove systemd --user timer
EOF
      ;;
    *) die "autosync: unknown subcommand: $sub (try 'gdrive-lib autosync help')" ;;
  esac
}
