#!/usr/bin/env bash
# Antigravity SessionStart hook for agy-gdrive:
# Idempotently ensures ai-drive: is mounted and refreshes 00_INDEX.md on startup.
set -euo pipefail

CLI="${GDRIVE_LIB_CLI:-$HOME/.local/bin/gdrive-lib}"
if [[ ! -x "$CLI" ]]; then
  CLI="$HOME/tools/agy-gdrive/bin/gdrive-lib"
fi

msg="agy-gdrive: gdrive-lib CLI not found."
inbox_note=""
if [[ -x "$CLI" ]]; then
  if ! "$CLI" mount --status >/dev/null 2>&1; then
    "$CLI" mount >/dev/null 2>&1 || true
  fi

  if "$CLI" mount --status >/dev/null 2>&1; then
    inbox_count="$(find "$HOME/tools/agy-gdrive/gdrive-lib/02_inbox" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')"
    if [[ "${inbox_count:-0}" -gt 0 ]]; then
      inbox_note=" Pending 02_inbox files: ${inbox_count}."
    fi
    if "$CLI" index --write >/dev/null 2>&1; then
      msg="agy-gdrive: workspace mounted at ~/tools/agy-gdrive/gdrive-lib and 00_INDEX.md refreshed on SessionStart.${inbox_note}"
    else
      msg="agy-gdrive: workspace mounted at ~/tools/agy-gdrive/gdrive-lib, but 00_INDEX.md refresh failed (run gdrive-lib doctor).${inbox_note}"
    fi
  else
    msg="agy-gdrive: workspace not mounted (run gdrive-lib init && gdrive-lib mount); remote mode via gdrive-lib rc is still available."
  fi
fi

mode_note=" Route all Google Drive, gemini-workspace, handoff, Voyager export, Skill bundle, and archive/delete requests through the gdrive-mode skill (~/.agy-profiles/gdrive/.agents/plugins/agy-gdrive/skills/gdrive-mode/SKILL.md) automatically."
full_msg="${msg}${mode_note}"

# Emit valid Antigravity SessionStart JSON payload.
escaped="${full_msg//\\/\\\\}"
escaped="${escaped//\"/\\\"}"
printf '{"injectSteps":[{"systemMessage":{"systemMessage":"%s"}}]}\n' "$escaped"
