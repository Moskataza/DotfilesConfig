#!/usr/bin/env bash
# Idempotently install agy-gdrive strictly into ~/.agy-profiles/gdrive and wire zsh shims.
# Never modifies ~/.agy-profiles/matt or ~/.gemini/config/.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILES_DIR="${AGY_PROFILES_DIR:-$HOME/.agy-profiles}"
PROFILE_DIR="${AGY_GDRIVE_DIR:-$PROFILES_DIR/gdrive}"
PLUGIN_DST="$PROFILE_DIR/.agents/plugins/agy-gdrive"
LOCAL_BIN="$HOME/.local/bin"
ZSHRC="${ZSHRC_PATH:-$HOME/.zshrc}"
SKIP_ZSHRC=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile-dir) PROFILE_DIR="$2"; PLUGIN_DST="$PROFILE_DIR/.agents/plugins/agy-gdrive"; shift 2 ;;
    --skip-zshrc) SKIP_ZSHRC=1; shift ;;
    *) echo "install.sh: unknown option: $1" >&2; exit 1 ;;
  esac
done

chmod +x "$REPO_DIR/bin/gdrive-lib" "$REPO_DIR/bin/install.sh"
[[ -f "$REPO_DIR/plugin/hooks/session-start.sh" ]] && chmod +x "$REPO_DIR/plugin/hooks/session-start.sh"

# 1. Atomic install of plugin into isolated ~/.agy-profiles/gdrive
mkdir -p "$(dirname "$PLUGIN_DST")"
STAGE_DIR="$(mktemp -d "$(dirname "$PLUGIN_DST")/.agy-gdrive.stage.XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

cp -R "$REPO_DIR/plugin/." "$STAGE_DIR/"
rm -rf "$PLUGIN_DST"
mv "$STAGE_DIR" "$PLUGIN_DST"
trap - EXIT
echo "Installed plugin -> $PLUGIN_DST"

# 2. Symlink gdrive-lib CLI into ~/.local/bin
mkdir -p "$LOCAL_BIN"
ln -sfn "$REPO_DIR/bin/gdrive-lib" "$LOCAL_BIN/gdrive-lib"
echo "Linked CLI       -> $LOCAL_BIN/gdrive-lib"

# 3. Ensure local mount dir exists (gitignored)
mkdir -p "$REPO_DIR/gdrive-lib"

# 4. Idempotently wire agy-gdrive & agy-gdrive-shim into ~/.zshrc
if [[ "$SKIP_ZSHRC" -eq 0 && -f "$ZSHRC" ]]; then
  START_MARK="# >>> agy-gdrive >>>"
  END_MARK="# <<< agy-gdrive <<<"
  BLOCK="$START_MARK
export AGY_GDRIVE_DIR=\"\${AGY_GDRIVE_DIR:-\$AGY_PROFILES_DIR/gdrive}\"

agy-gdrive() {
    AGY_PROFILE=\"gdrive\" AGY_PROFILE_DIR=\"\$AGY_GDRIVE_DIR\" agy \"\$@\"
}

agy-gdrive-shim() {
    AGY_PROFILE=\"gdrive\" AGY_PROFILE_DIR=\"\$AGY_GDRIVE_DIR\" agy-shim \"\$@\"
}
$END_MARK"

  tmp="$(mktemp "${ZSHRC}.tmp.XXXXXX")"
  if grep -Fq "$START_MARK" "$ZSHRC"; then
    awk -v s="$START_MARK" -v e="$END_MARK" -v b="$BLOCK" '
      $0 == s { print b; skip = 1; next }
      $0 == e { skip = 0; next }
      !skip { print }
    ' "$ZSHRC" > "$tmp"
  else
    cat "$ZSHRC" > "$tmp"
    printf '\n%s\n' "$BLOCK" >> "$tmp"
  fi
  mv -f "$tmp" "$ZSHRC"
  echo "Updated shell    -> $ZSHRC (agy-gdrive, agy-gdrive-shim)"
fi

echo "Done. Isolated profile ready at $PROFILE_DIR (agy-matt untouched)."
