#!/usr/bin/env bash
# Shared rclone boundary guards for agy-gdrive.
# All remote operations MUST go through these helpers.

GDRIVE_LIB_HOME="${GDRIVE_LIB_HOME:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
GDRIVE_ALIAS="${GDRIVE_ALIAS:-ai-drive}"
GDRIVE_BASE_REMOTE="${GDRIVE_BASE_REMOTE:-gdrive}"
GDRIVE_REMOTE_ROOT="${GDRIVE_REMOTE_ROOT:-gemini-workspace}"
GDRIVE_MOUNT_DIR="${GDRIVE_MOUNT_DIR:-$GDRIVE_LIB_HOME/gdrive-lib}"

# Standard safety flags: skip virtual Google Docs (break sync/hash) and Drive shortcuts.
RCLONE_SAFE_FLAGS=(
  --drive-skip-gdocs
  --drive-skip-shortcuts
)

# Allowlisted safe rclone subcommands for `gdrive-lib rc`.
# Destructive commands (delete, deletefile, purge, rmdirs) are intentionally excluded here
# and routed through `gdrive-lib delete` which requires explicit --confirm-delete.
RCLONE_SAFE_SUBCMDS=(
  ls lsf lsl lsd lsjson tree cat
  copy copyto moveto mkdir
  size about link md5sum sha1sum dedupe check
)

resolve_scope_remote() {
  local scope="$1"
  case "$scope" in
    ai-drive|workspace) printf '%s' "$GDRIVE_ALIAS" ;;
    gdrive|full) printf '%s' "$GDRIVE_BASE_REMOTE" ;;
    *) die "invalid scope '$scope' (expected 'ai-drive' or 'gdrive')" ;;
  esac
}

require_remote() {
  local remote="$1"
  require_rclone
  rclone listremotes 2>/dev/null | grep -qx "${remote}:" \
    || die "rclone remote '${remote}:' not found in config"
}

is_safe_rclone_subcmd() {
  local target="$1" s
  for s in "${RCLONE_SAFE_SUBCMDS[@]}"; do
    [[ "$s" == "$target" ]] && return 0
  done
  return 1
}

STANDARD_DIRS=(
  "01_prompts"
  "02_inbox"
  "03_projects"
  "04_skills"
  "05_gdocs_quarantine"
  "99_archive"
)

die() {
  echo "gdrive-lib: error: $*" >&2
  exit 1
}

require_rclone() {
  command -v rclone >/dev/null 2>&1 || die "rclone is not installed or not in PATH"
}

alias_exists() {
  require_rclone
  rclone listremotes 2>/dev/null | grep -qx "${GDRIVE_ALIAS}:"
}

require_alias() {
  alias_exists || die "rclone alias '${GDRIVE_ALIAS}:' not found. Run: gdrive-lib init"
}

is_mounted() {
  local dir="${1:-$GDRIVE_MOUNT_DIR}"
  if command -v mountpoint >/dev/null 2>&1; then
    mountpoint -q "$dir" 2>/dev/null
  else
    grep -qs " $dir " /proc/mounts 2>/dev/null
  fi
}

# Validate a user-supplied relative path so it cannot escape the workspace root.
validate_rel_path() {
  local rel="$1"
  [[ -n "$rel" ]] || die "relative path must not be empty"
  [[ "$rel" != /* ]] || die "path must be relative, not absolute: $rel"
  [[ "$rel" != *".."* ]] || die "path traversal ('..') is forbidden: $rel"
  [[ "$rel" != "05_gdocs_quarantine"* ]] || die "05_gdocs_quarantine is Drive-only and excluded from rclone operations"
}

validate_slug() {
  local slug="$1"
  [[ "$slug" =~ ^[a-z0-9][a-z0-9_-]{0,63}$ ]] || die "invalid slug '$slug' (use lowercase a-z, 0-9, -, _)"
}

# Atomic write helper for local files (temp file in same directory + mv).
atomic_write_file() {
  local target="$1"
  local content="$2"
  local dir tmp
  dir="$(dirname "$target")"
  mkdir -p "$dir"
  tmp="$(mktemp "$dir/.tmp.XXXXXX")"
  printf '%s' "$content" > "$tmp"
  mv -f "$tmp" "$target"
}

# Resolve active workspace root: mounted local dir if live, else empty (caller uses rclone).
active_local_root() {
  if [[ -n "${GDRIVE_LOCAL_OVERRIDE:-}" && -d "${GDRIVE_LOCAL_OVERRIDE}" ]]; then
    printf '%s' "$GDRIVE_LOCAL_OVERRIDE"
    return 0
  fi
  if is_mounted "$GDRIVE_MOUNT_DIR"; then
    printf '%s' "$GDRIVE_MOUNT_DIR"
    return 0
  fi
  return 1
}

rclone_safe() {
  require_rclone
  rclone "${RCLONE_SAFE_FLAGS[@]}" "$@"
}
