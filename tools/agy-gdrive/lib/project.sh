#!/usr/bin/env bash
# Project lifecycle commands for gemini-workspace (03_projects/<slug>/).
# Keeps shared state (CONTEXT.md, TASKS.md, src/, docs/, refs/, logs/, outputs/)
# cleanly separated from per-account states (states/<acc>.md) and strictly additive
# Mastery Mode (learning/).

VALID_PLAYBOOKS="deep-research-wiki|longform-canvas|multimodal-corpus|socratic-tutoring|architecture-redteam|custom"

validate_playbook() {
  local pb="$1"
  [[ "$pb" =~ ^($VALID_PLAYBOOKS)$ ]] \
    || die "invalid playbook '$pb' (expected one of: ${VALID_PLAYBOOKS//|/, })"
}

validate_role() {
  local role="$1"
  [[ "$role" =~ ^(proposer|reviewer|auditor)$ ]] \
    || die "invalid role '$role' (expected proposer, reviewer, or auditor)"
}

validate_mastery_stage() {
  local stage="$1"
  [[ "$stage" =~ ^(1|2|3|graduated)$ ]] \
    || die "invalid mastery stage '$stage' (expected 1, 2, 3, or graduated)"
}

# Update or insert a single flat YAML frontmatter key without touching body lines.
set_fm_field() {
  local file="$1"
  local key="$2"
  local val="$3"
  local updated
  updated="$(awk -v k="$key" -v v="$val" '
    BEGIN { in_fm = 0; done_fm = 0; found = 0 }
    NR == 1 && $0 == "---" { in_fm = 1; print; next }
    in_fm && !done_fm && $0 == "---" {
      if (!found) print k ": " v
      done_fm = 1
      print
      next
    }
    in_fm && !done_fm && $0 ~ "^" k ":[[:space:]]*" {
      print k ": " v
      found = 1
      next
    }
    { print }
  ' "$file")"
  atomic_write_file "$file" "$updated"$'\n'
}

require_mounted_root() {
  local root=""
  root="$(active_local_root)" || die "project commands require mounted workspace (run: gdrive-lib mount)"
  printf '%s' "${root%/}"
}

render_template_file() {
  local tpl="$1"
  local slug="$2"
  local title="$3"
  local account="$4"
  local playbook="$5"
  local role="$6"
  local today="$7"
  local now_iso="$8"

  awk \
    -v slug="$slug" \
    -v title="$title" \
    -v acc="$account" \
    -v pb="$playbook" \
    -v role="$role" \
    -v today="$today" \
    -v now_iso="$now_iso" '
    BEGIN {
      gsub(/&/, "\\\\&", title)
    }
    {
      gsub(/<project-slug>/, slug)
      gsub(/<Project Title>/, title)
      gsub(/<initial-account>/, acc)
      gsub(/<account-id>/, acc)
      gsub(/<prev-account>/, acc)
      gsub(/<playbook>/, pb)
      gsub(/<deep-research-wiki \| longform-canvas \| multimodal-corpus \| socratic-tutoring \| architecture-redteam \| custom>/, pb)
      gsub(/YYYY-MM-DDTHH:MM:SSZ/, now_iso)
      gsub(/YYYY-MM-DD/, today)
      if ($0 == "role: proposer" && role != "") $0 = "role: " role
      print
    }
  ' "$tpl"
}

project_create_account_state() {
  local root="$1"
  local slug="$2"
  local account="$3"
  local role="$4"
  local pdir="$root/03_projects/$slug"
  local sfile="$pdir/states/${account}.md"

  mkdir -p "$pdir/states"
  if [[ -f "$sfile" ]]; then
    echo "project: account state already exists (kept): 03_projects/$slug/states/${account}.md"
    return 0
  fi

  local tpl="$GDRIVE_LIB_HOME/templates/workspace/01_prompts/templates/ACCOUNT_STATE_TEMPLATE.md"
  [[ -f "$tpl" ]] || die "missing template: $tpl"

  local today now_iso title content
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  title="$(extract_fm_field "$pdir/CONTEXT.md" title 2>/dev/null || true)"
  [[ -n "$title" ]] || title="$slug"

  content="$(render_template_file "$tpl" "$slug" "$title" "$account" "custom" "$role" "$today" "$now_iso")"
  atomic_write_file "$sfile" "$content"$'\n'
  echo "project: created account state 03_projects/$slug/states/${account}.md (role=$role)"
}

project_mastery_enable() {
  local root="$1"
  local slug="$2"
  local pdir="$root/03_projects/$slug"
  local ctx="$pdir/CONTEXT.md"
  [[ -f "$ctx" ]] || die "project not found (missing CONTEXT.md): 03_projects/$slug"

  local today now_iso title account
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  title="$(extract_fm_field "$ctx" title)"
  [[ -n "$title" ]] || title="$slug"
  account="$(extract_fm_field "$ctx" active_account)"
  [[ -n "$account" ]] || account="$(extract_fm_field "$ctx" account)"
  [[ -n "$account" ]] || account="local-agent"

  mkdir -p "$pdir/learning/attempts" "$pdir/learning/audits"

  local mfile="$pdir/learning/MASTERY.md"
  if [[ ! -f "$mfile" ]]; then
    local tpl="$GDRIVE_LIB_HOME/templates/workspace/01_prompts/templates/MASTERY_TEMPLATE.md"
    [[ -f "$tpl" ]] || die "missing template: $tpl"
    local content
    content="$(render_template_file "$tpl" "$slug" "$title" "$account" "custom" "" "$today" "$now_iso")"
    atomic_write_file "$mfile" "$content"$'\n'
    echo "project: created additive Mastery Mode ledger 03_projects/$slug/learning/MASTERY.md"
  else
    echo "project: Mastery Mode ledger already exists (kept): 03_projects/$slug/learning/MASTERY.md"
  fi

  local cur_stage
  cur_stage="$(extract_fm_field "$ctx" mastery_stage)"
  set_fm_field "$ctx" mastery_mode "true"
  if [[ -z "$cur_stage" || "$cur_stage" == "none" ]]; then
    set_fm_field "$ctx" mastery_stage "1"
  fi
  set_fm_field "$ctx" updated "$today"
  set_fm_field "$ctx" updated_at "$now_iso"

  # Strictly additive append to CONTEXT.md (never overwrites prior sections).
  if ! grep -q '^## Learning (Mastery Mode)' "$ctx"; then
    local existing append_block
    existing="$(cat "$ctx")"
    append_block="

## Learning (Mastery Mode)
- **Enabled**: \`$today\` (strictly additive; existing project files untouched)
- **Ledger**: \`03_projects/$slug/learning/MASTERY.md\`
- **Attempts**: \`03_projects/$slug/learning/attempts/\`
- **Audits**: \`03_projects/$slug/learning/audits/\`"
    atomic_write_file "$ctx" "${existing}${append_block}"$'\n'
  fi
}

next_project_prefix() {
  local root="$1"
  local max=0 d base num
  if [[ -d "$root/03_projects" ]]; then
    for d in "$root/03_projects"/[0-9][0-9]_*; do
      [[ -d "$d" ]] || continue
      base="$(basename "$d")"
      num="${base%%_*}"
      num=$((10#$num))
      if (( num > max )); then
        max="$num"
      fi
    done
  fi
  printf '%02d' $((max + 1))
}

cmd_project_init() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "usage: gdrive-lib project init <slug> [--title \"...\"] [--playbook <id>] [--account <acc>] [--mastery]"
  shift
  validate_slug "$slug"

  local title="$slug" playbook="custom" account="acc1" mastery=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --title) title="$2"; shift 2 ;;
      --playbook) playbook="$2"; shift 2 ;;
      --account) account="$2"; shift 2 ;;
      --mastery) mastery=1; shift ;;
      *) die "project init: unknown option: $1" ;;
    esac
  done

  validate_playbook "$playbook"
  validate_slug "$account"

  local root
  root="$(require_mounted_root)"
  if [[ ! "$slug" =~ ^[0-9]{2}_ ]]; then
    local prefix
    prefix="$(next_project_prefix "$root")"
    slug="${prefix}_${slug}"
  fi
  local pdir="$root/03_projects/$slug"
  mkdir -p "$pdir/src/code" "$pdir/src/writing" "$pdir/docs" "$pdir/refs" "$pdir/logs" "$pdir/outputs" "$pdir/states"

  local today now_iso tpl content
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  if [[ ! -f "$pdir/CONTEXT.md" ]]; then
    tpl="$GDRIVE_LIB_HOME/templates/workspace/01_prompts/templates/PROJECT_CONTEXT_TEMPLATE.md"
    [[ -f "$tpl" ]] || die "missing template: $tpl"
    content="$(render_template_file "$tpl" "$slug" "$title" "$account" "$playbook" "proposer" "$today" "$now_iso")"
    atomic_write_file "$pdir/CONTEXT.md" "$content"$'\n'
    echo "project: created 03_projects/$slug/CONTEXT.md"
  else
    echo "project: CONTEXT.md already exists (kept): 03_projects/$slug/CONTEXT.md"
  fi

  if [[ ! -f "$pdir/TASKS.md" ]]; then
    tpl="$GDRIVE_LIB_HOME/templates/workspace/01_prompts/templates/TASKS_TEMPLATE.md"
    [[ -f "$tpl" ]] || die "missing template: $tpl"
    content="$(render_template_file "$tpl" "$slug" "$title" "$account" "$playbook" "proposer" "$today" "$now_iso")"
    atomic_write_file "$pdir/TASKS.md" "$content"$'\n'
    echo "project: created 03_projects/$slug/TASKS.md"
  fi

  project_create_account_state "$root" "$slug" "$account" "proposer"

  if (( mastery == 1 )); then
    project_mastery_enable "$root" "$slug"
  fi

  cmd_index --write >/dev/null
  echo "project: initialized 03_projects/$slug/ (playbook=$playbook, account=$account, mastery=$mastery)"
}

cmd_project_status() {
  local target_slug="${1:-}"
  local root
  root="$(require_mounted_root)"

  if [[ -n "$target_slug" ]]; then
    validate_slug "$target_slug"
    local pdir="$root/03_projects/$target_slug"
    [[ -d "$pdir" ]] || die "project not found: 03_projects/$target_slug"
    local ctx="$pdir/CONTEXT.md"
    echo "Project: $target_slug"
    if [[ -f "$ctx" ]]; then
      echo "  title:          $(extract_fm_field "$ctx" title)"
      echo "  status:         $(extract_fm_field "$ctx" status)"
      echo "  phase:          $(extract_fm_field "$ctx" phase)"
      echo "  playbook:       $(extract_fm_field "$ctx" playbook)"
      echo "  handoff_id:     $(extract_fm_field "$ctx" handoff_id)"
      echo "  active_account: $(extract_fm_field "$ctx" active_account)"
      echo "  mastery_mode:   $(extract_fm_field "$ctx" mastery_mode) (stage: $(extract_fm_field "$ctx" mastery_stage))"
      echo "  updated:        $(extract_fm_field "$ctx" updated)"
    fi
    local sf sname srole
    echo "  accounts:"
    if [[ -d "$pdir/states" ]]; then
      for sf in "$pdir/states"/*.md; do
        [[ -f "$sf" ]] || continue
        sname="$(basename "$sf" .md)"
        srole="$(extract_fm_field "$sf" role)"
        echo "    - $sname (role=${srole:-unknown})"
      done
    fi
    return 0
  fi

  echo "| Project | Status | Playbook | Handoff | Active Acc | Mastery | States |"
  echo "| :--- | :--- | :--- | :--- | :--- | :--- | :--- |"
  local d slug ctx status pb hid acc mm ms states_count
  for d in "$root/03_projects"/*; do
    [[ -d "$d" ]] || continue
    slug="$(basename "$d")"
    ctx="$d/CONTEXT.md"
    if [[ -f "$ctx" ]]; then
      status="$(extract_fm_field "$ctx" status)"
      pb="$(extract_fm_field "$ctx" playbook)"
      hid="$(extract_fm_field "$ctx" handoff_id)"
      acc="$(extract_fm_field "$ctx" active_account)"
      mm="$(extract_fm_field "$ctx" mastery_mode)"
      ms="$(extract_fm_field "$ctx" mastery_stage)"
    else
      status="-" pb="-" hid="-" acc="-" mm="false" ms="none"
    fi
    states_count=0
    if [[ -d "$d/states" ]]; then
      states_count="$(find "$d/states" -maxdepth 1 -type f -name '*.md' | wc -l | tr -d ' ')"
    fi
    echo "| $slug | ${status:--} | ${pb:--} | ${hid:--} | ${acc:--} | ${mm:-false}/${ms:-none} | $states_count |"
  done
}

cmd_project_account() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "usage: gdrive-lib project account <slug> --account <acc> [--role proposer|reviewer|auditor]"
  shift
  validate_slug "$slug"

  local account="" role="reviewer"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --account) account="$2"; shift 2 ;;
      --role) role="$2"; shift 2 ;;
      *) die "project account: unknown option: $1" ;;
    esac
  done
  [[ -n "$account" ]] || die "project account requires --account <acc>"
  validate_slug "$account"
  validate_role "$role"

  local root
  root="$(require_mounted_root)"
  [[ -d "$root/03_projects/$slug" ]] || die "project not found: 03_projects/$slug"

  project_create_account_state "$root" "$slug" "$account" "$role"
  cmd_index --write >/dev/null
}

cmd_project_mastery() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "usage: gdrive-lib project mastery <slug> (--enable | --stage 1|2|3|graduated | --disable)"
  shift
  validate_slug "$slug"

  local action="" stage=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --enable) action="enable"; shift ;;
      --disable) action="disable"; shift ;;
      --stage) action="stage"; stage="$2"; shift 2 ;;
      *) die "project mastery: unknown option: $1" ;;
    esac
  done
  [[ -n "$action" ]] || die "project mastery requires --enable, --stage <1|2|3|graduated>, or --disable"

  local root
  root="$(require_mounted_root)"
  local pdir="$root/03_projects/$slug"
  local ctx="$pdir/CONTEXT.md"
  [[ -f "$ctx" ]] || die "project not found: 03_projects/$slug"

  local today now_iso
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

  case "$action" in
    enable)
      project_mastery_enable "$root" "$slug"
      ;;
    stage)
      validate_mastery_stage "$stage"
      project_mastery_enable "$root" "$slug"
      set_fm_field "$ctx" mastery_stage "$stage"
      set_fm_field "$ctx" updated "$today"
      set_fm_field "$ctx" updated_at "$now_iso"
      set_fm_field "$pdir/learning/MASTERY.md" mastery_stage "$stage"
      set_fm_field "$pdir/learning/MASTERY.md" updated "$today"
      echo "project: updated Mastery Mode stage for '$slug' -> $stage"
      ;;
    disable)
      set_fm_field "$ctx" mastery_mode "false"
      set_fm_field "$ctx" updated "$today"
      set_fm_field "$ctx" updated_at "$now_iso"
      echo "project: paused Mastery Mode for '$slug' (learning/ preserved)"
      ;;
  esac

  cmd_index --write >/dev/null
}

cmd_project_playbook() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "usage: gdrive-lib project playbook <slug> --set <id>"
  shift
  validate_slug "$slug"

  local pb=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --set) pb="$2"; shift 2 ;;
      *) die "project playbook: unknown option: $1" ;;
    esac
  done
  [[ -n "$pb" ]] || die "project playbook requires --set <id>"
  validate_playbook "$pb"

  local root
  root="$(require_mounted_root)"
  local ctx="$root/03_projects/$slug/CONTEXT.md"
  [[ -f "$ctx" ]] || die "project not found: 03_projects/$slug"

  local today now_iso
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  set_fm_field "$ctx" playbook "$pb"
  set_fm_field "$ctx" updated "$today"
  set_fm_field "$ctx" updated_at "$now_iso"
  cmd_index --write >/dev/null
  echo "project: bound playbook '$pb' to 03_projects/$slug/CONTEXT.md"
}

cmd_project_archive() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "usage: gdrive-lib project archive <slug> [--force]"
  shift
  validate_slug "$slug"

  local force=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --force) force=1; shift ;;
      *) die "project archive: unknown option: $1" ;;
    esac
  done

  local root
  root="$(require_mounted_root)"
  local pdir="$root/03_projects/$slug"
  [[ -d "$pdir" ]] || die "project not found: 03_projects/$slug"

  if (( force == 0 )); then
    if ! find "$pdir/logs" -maxdepth 1 -type f -name '*_retro_*.md' 2>/dev/null | grep -q .; then
      die "no retrospective (*_retro_<acc>.md) found in 03_projects/$slug/logs/. Write one first or pass --force."
    fi
  fi

  cmd_archive "03_projects/$slug"
  cmd_index --write >/dev/null
}

sync_repo_skip_reason() {
  local rel="$1"
  local full="$2"
  local max_bytes="$3"
  local base lower_rel lower_base

  base="$(basename "$rel")"
  lower_rel="$(printf '%s' "$rel" | tr '[:upper:]' '[:lower:]')"
  lower_base="$(printf '%s' "$base" | tr '[:upper:]' '[:lower:]')"

  if [[ -L "$full" ]]; then
    printf 'symlink'
    return 0
  fi

  case "/$lower_rel/" in
    */.git/*|*/node_modules/*|*/__pycache__/*|*/.venv/*|*/venv/*|*/dist/*|*/build/*|*/target/*|*/.next/*|*/.cache/*)
      printf 'excluded-dir'
      return 0
      ;;
  esac

  case "$lower_base" in
    .env|.env.*|*.env|*.pem|*.key|*.p12|*.pfx|*.jks|*id_rsa*|*id_ed25519*|*secret*|*token*|*credential*|rclone.conf|hosts.yml|.npmrc|settings.local.json|*.db|*.sqlite|*.sqlite3|*history*|*.pyc|*.pyo|.ds_store|.sync-index.json|*:zone.identifier)
      printf 'sensitive-or-noise'
      return 0
      ;;
  esac

  local size_bytes
  size_bytes="$(wc -c < "$full" | tr -d ' ')"
  if (( size_bytes > max_bytes )); then
    printf 'exceeds-size-limit(%sB)' "$size_bytes"
    return 0
  fi

  if (( size_bytes > 0 )) && ! grep -Iq . "$full"; then
    printf 'binary-file'
    return 0
  fi

  return 1
}

sync_repo_copy_one() {
  local repo_dir="$1"
  local rel="$2"
  local dst_root="$3"
  local max_bytes="$4"
  local synced_list="$5"
  local skipped_list="$6"
  local dst_prefix="$7"

  local full="$repo_dir/$rel"
  [[ -e "$full" || -L "$full" ]] || return 0

  local reason=""
  if reason="$(sync_repo_skip_reason "$rel" "$full" "$max_bytes")"; then
    printf -- '- `%s` (%s)\n' "$rel" "$reason" >> "$skipped_list"
    return 0
  fi

  local dst="$dst_root/$rel"
  mkdir -p "$(dirname "$dst")"
  cp "$full" "$dst"
  printf -- '- `%s/%s`\n' "$dst_prefix" "$rel" >> "$synced_list"
}

cmd_project_sync_repo() {
  local slug="${1:-}"
  [[ -n "$slug" ]] || die "usage: gdrive-lib project sync-repo <slug> --from <repo-path> [--category code|writing|<slug>] [--include <rel-path> ...] [--max-file-kb 256]"
  shift
  validate_slug "$slug"

  local repo_path="" category="code" max_file_kb=256
  local -a includes=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --from) repo_path="$2"; shift 2 ;;
      --category) category="$2"; shift 2 ;;
      --include) includes+=("$2"); shift 2 ;;
      --max-file-kb) max_file_kb="$2"; shift 2 ;;
      *) die "project sync-repo: unknown option: $1" ;;
    esac
  done

  [[ -n "$repo_path" ]] || die "project sync-repo requires --from <repo-path>"
  [[ -d "$repo_path" ]] || die "source repo directory not found: $repo_path"
  validate_slug "$category"
  [[ "$max_file_kb" =~ ^[0-9]+$ ]] || die "--max-file-kb must be a positive integer"
  local max_bytes=$(( max_file_kb * 1024 ))

  local abs_repo
  abs_repo="$(cd "$repo_path" && pwd)"

  local root
  root="$(require_mounted_root)"
  local pdir="$root/03_projects/$slug"
  [[ -d "$pdir" ]] || die "project not found (run 'gdrive-lib project init $slug' first): 03_projects/$slug"

  mkdir -p "$pdir/src/$category" "$pdir/docs/repo"

  local tmp_synced_docs tmp_synced_src tmp_skipped
  tmp_synced_docs="$(mktemp)"
  tmp_synced_src="$(mktemp)"
  tmp_skipped="$(mktemp)"

  # 1. Auto-sync standard repo documentation into docs/repo/
  local doc_file
  for doc_file in README.md AGENTS.md CLAUDE.md; do
    if [[ -f "$abs_repo/$doc_file" || -L "$abs_repo/$doc_file" ]]; then
      sync_repo_copy_one "$abs_repo" "$doc_file" "$pdir/docs/repo" "$max_bytes" "$tmp_synced_docs" "$tmp_skipped" "docs/repo"
    fi
  done
  if [[ -d "$abs_repo/docs" && ! -L "$abs_repo/docs" ]]; then
    local f rel
    while IFS= read -r f; do
      rel="${f#"$abs_repo"/}"
      sync_repo_copy_one "$abs_repo" "$rel" "$pdir/docs/repo" "$max_bytes" "$tmp_synced_docs" "$tmp_skipped" "docs/repo"
    done < <(find "$abs_repo/docs" -maxdepth 2 -type f -name '*.md' | LC_ALL=C sort)
  fi

  # 2. Sync explicitly included source files or directories into src/<category>/
  local inc inc_full f rel
  for inc in "${includes[@]+"${includes[@]}"}"; do
    validate_rel_path "$inc"
    inc="${inc#./}"
    inc="${inc%/}"
    inc_full="$abs_repo/$inc"
    [[ -e "$inc_full" || -L "$inc_full" ]] || die "include path not found in repo: $inc"
    if [[ -d "$inc_full" && ! -L "$inc_full" ]]; then
      while IFS= read -r f; do
        rel="${f#"$abs_repo"/}"
        sync_repo_copy_one "$abs_repo" "$rel" "$pdir/src/$category" "$max_bytes" "$tmp_synced_src" "$tmp_skipped" "src/$category"
      done < <(find "$inc_full" \( -name .git -o -name node_modules -o -name __pycache__ -o -name .venv \) -prune -o \( -type f -o -type l \) -print | LC_ALL=C sort)
    else
      sync_repo_copy_one "$abs_repo" "$inc" "$pdir/src/$category" "$max_bytes" "$tmp_synced_src" "$tmp_skipped" "src/$category"
    fi
  done

  # 3. Collect git metadata (if repo is a git worktree)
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

  # 4. Build bounded top-level directory snapshot (depth <= 2, max 80 lines)
  local tree_lines
  tree_lines="$(
    cd "$abs_repo" && find . -mindepth 1 -maxdepth 2 \
      \( -name .git -o -name node_modules -o -name __pycache__ -o -name .venv -o -name dist -o -name build \) -prune \
      -o -print \
      | sed 's|^\./||' | LC_ALL=C sort | head -n 80
  )"

  local today now_iso synced_docs_block synced_src_block skipped_block facts_content
  today="$(date +%Y-%m-%d)"
  now_iso="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  synced_docs_block="$( [[ -s "$tmp_synced_docs" ]] && cat "$tmp_synced_docs" || printf -- '- (none)\n' )"
  synced_src_block="$( [[ -s "$tmp_synced_src" ]] && cat "$tmp_synced_src" || printf -- '- (none — pass `--include <rel-path>` to copy source files)\n' )"
  skipped_block="$( [[ -s "$tmp_skipped" ]] && cat "$tmp_skipped" || printf -- '- (none)\n' )"
  rm -f "$tmp_synced_docs" "$tmp_synced_src" "$tmp_skipped"

  facts_content="---
project: $slug
kind: codebase_facts
source_repo: $abs_repo
source_branch: $git_branch
source_commit: $git_commit
source_dirty: $git_dirty
category: $category
synced_at: $now_iso
updated: $today
---

# Codebase Ground-Truth Snapshot: $slug

> Read-only snapshot synced from local production repository. Do not edit source copies here; re-run \`gdrive-lib project sync-repo $slug --from \"$abs_repo\"\` after local changes.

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

  atomic_write_file "$pdir/docs/CODEBASE_FACTS.md" "$facts_content"$'\n'

  if [[ -f "$pdir/CONTEXT.md" ]]; then
    set_fm_field "$pdir/CONTEXT.md" updated "$today"
    set_fm_field "$pdir/CONTEXT.md" updated_at "$now_iso"
  fi

  cmd_index --write >/dev/null
  echo "project: synced repo facts -> 03_projects/$slug/docs/CODEBASE_FACTS.md (commit=$git_commit, category=$category)"
}

cmd_project() {
  local sub="${1:-help}"
  shift || true
  case "$sub" in
    init) cmd_project_init "$@" ;;
    status) cmd_project_status "$@" ;;
    account) cmd_project_account "$@" ;;
    mastery) cmd_project_mastery "$@" ;;
    playbook) cmd_project_playbook "$@" ;;
    sync-repo) cmd_project_sync_repo "$@" ;;
    archive) cmd_project_archive "$@" ;;
    help|-h|--help)
      cat <<EOF
Usage: gdrive-lib project <subcommand> [args]

Subcommands:
  init      <slug> [--title "..."] [--playbook <id>] [--account <acc>] [--mastery]
  status    [<slug>]
  account   <slug> --account <acc> [--role proposer|reviewer|auditor]
  mastery   <slug> (--enable | --stage 1|2|3|graduated | --disable)
  playbook  <slug> --set <id>
  sync-repo <slug> --from <repo-path> [--category code|writing|<slug>] [--include <rel-path> ...] [--max-file-kb 256]
  archive   <slug> [--force]
EOF
      ;;
    *) die "project: unknown subcommand: $sub (try 'gdrive-lib project help')" ;;
  esac
}
