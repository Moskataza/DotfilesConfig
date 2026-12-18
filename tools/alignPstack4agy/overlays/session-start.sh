#!/bin/sh
set -eu

if [ "${PSTACK_SESSION_HOOK:-}" = "off" ]; then
  exit 0
fi

profile_dir="${AGY_PROFILE_DIR:-${AGY_PSTACK_ORIGIN_DIR:-$HOME/.agy-profiles/pstack-origin}}"
sheet="${profile_dir}/.agents/pstack-models.md"
if [ ! -f "$sheet" ] && [ -f "$HOME/.gemini/config/pstack-models.md" ]; then
  sheet="$HOME/.gemini/config/pstack-models.md"
fi

if [ -f "$sheet" ] && [ -r "$sheet" ]; then
  if tr -d '\r' < "$sheet" | grep -Eiq '^[[:space:]]*session hook:[[:space:]]*off[[:space:]]*$'; then
    exit 0
  fi
fi

script_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
mandate_file="${script_dir}/session-start-agy.md"
if [ ! -f "$mandate_file" ]; then
  exit 0
fi

exec node -e '
const fs = require("node:fs");
const msg = fs.readFileSync(process.argv[1], "utf8").trimEnd();
process.stdout.write(JSON.stringify({ injectSteps: [{ systemMessage: { systemMessage: msg } }] }) + "\n");
' "$mandate_file"
