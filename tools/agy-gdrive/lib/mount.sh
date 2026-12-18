#!/usr/bin/env bash
# Idempotent WSL2/Linux FUSE mount management for ai-drive:.

cmd_mount() {
  local dir="$GDRIVE_MOUNT_DIR"
  local action="mount"
  local poll_interval="${GDRIVE_POLL_INTERVAL:-30s}"
  local cache_mode="${GDRIVE_VFS_CACHE_MODE:-full}"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --dir) dir="$2"; shift 2 ;;
      --unmount) action="unmount"; shift ;;
      --status) action="status"; shift ;;
      --poll) poll_interval="$2"; shift 2 ;;
      --cache-mode) cache_mode="$2"; shift 2 ;;
      *) die "mount: unknown option: $1" ;;
    esac
  done

  if [[ "$action" == "status" ]]; then
    if is_mounted "$dir"; then
      echo "MOUNTED: ${GDRIVE_ALIAS}: -> $dir"
      return 0
    else
      echo "NOT_MOUNTED: $dir"
      return 1
    fi
  fi

  if [[ "$action" == "unmount" ]]; then
    if ! is_mounted "$dir"; then
      echo "Already unmounted: $dir"
      return 0
    fi
    if command -v fusermount3 >/dev/null 2>&1; then
      fusermount3 -u "$dir" || fusermount3 -uz "$dir"
    elif command -v fusermount >/dev/null 2>&1; then
      fusermount -u "$dir" || fusermount -uz "$dir"
    else
      umount "$dir"
    fi
    echo "Unmounted: $dir"
    return 0
  fi

  require_alias
  [[ -e /dev/fuse ]] || die "/dev/fuse not available; use pure rclone CLI mode instead of mount"

  # Detect stale/broken FUSE mount (e.g. ENOTCONN after killed daemon) BEFORE mkdir -p.
  if grep -qs " $dir " /proc/mounts 2>/dev/null || is_mounted "$dir"; then
    if ls "$dir" >/dev/null 2>&1; then
      echo "Already mounted and healthy: ${GDRIVE_ALIAS}: -> $dir"
      return 0
    fi
    echo "Detected stale mount at $dir; cleaning up..." >&2
    fusermount3 -uz "$dir" 2>/dev/null || fusermount -uz "$dir" 2>/dev/null || umount -l "$dir" 2>/dev/null || true
  fi

  mkdir -p "$dir"

  mkdir -p "$GDRIVE_LIB_HOME/.state"
  local log_file="$GDRIVE_LIB_HOME/.state/mount.log"

  rclone mount "${GDRIVE_ALIAS}:" "$dir" \
    "${RCLONE_SAFE_FLAGS[@]}" \
    --vfs-cache-mode "$cache_mode" \
    --vfs-write-back 1s \
    --poll-interval "$poll_interval" \
    --dir-cache-time 5m \
    --daemon \
    --log-file "$log_file" \
    --log-level INFO

  # Wait briefly for mountpoint readiness.
  local i
  for i in 1 2 3 4 5 6 7 8 9 10; do
    if is_mounted "$dir"; then
      echo "Mounted: ${GDRIVE_ALIAS}: -> $dir (cache=$cache_mode, poll=$poll_interval)"
      return 0
    fi
    sleep 0.3
  done

  die "mount did not come up within timeout; inspect $log_file"
}
