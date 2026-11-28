#!/usr/bin/env bash
set -uo pipefail

JSON_INPUT="$(cat)"

# Parse fields from Antigravity CLI statusLine JSON payload in a single jq pass
eval "$(printf '%s' "$JSON_INPUT" | jq -r '
  def clean_dir:
    (. // "") | sub("^file://"; "");
  @sh "MODEL=\(.model.display_name // .model.id // "")",
  @sh "EFFORT=\(.model.effort // .effort.level // "")",
  @sh "DIR=\((.workspace.current_dir // .cwd // "") | clean_dir)",
  @sh "WIN_SIZE=\(.context_window.context_window_size // 0)",
  @sh "USED_PCT=\(.context_window.used_percentage // "")",
  @sh "REM_PCT=\(.context_window.remaining_percentage // "")",
  @sh "CUR_IN=\(.context_window.current_usage.input_tokens // 0)",
  @sh "CUR_CACHE_CREATE=\(.context_window.current_usage.cache_creation_input_tokens // 0)",
  @sh "CUR_CACHE_READ=\(.context_window.current_usage.cache_read_input_tokens // 0)",
  @sh "CUR_TOT=\(.context_window.current_usage.total_tokens // .context_window.used_tokens // 0)",
  @sh "TOT_IN=\(.context_window.total_input_tokens // 0)",
  @sh "TOT_OUT=\(.context_window.total_output_tokens // 0)",
  @sh "AGENT_NAME=\(.agent.name // "")",
  @sh "MODE_NAME=\(.mode // "")"
' 2>/dev/null)" || exit 0

# ANSI colors matching the screenshot layout
C_RESET=$'\033[0m'
C_SEP=$'\033[38;5;242m'     # dim gray dot separator
C_MODEL=$'\033[38;5;214m'   # warm amber/orange
C_CTX=$'\033[38;5;209m'     # orange/peach for context used/left
C_WIN=$'\033[38;5;216m'     # soft peach for window size
C_DIR=$'\033[38;5;114m'     # soft green for current folder
C_GIT=$'\033[38;5;111m'     # light blue for git branch
C_META=$'\033[38;5;248m'    # neutral gray for agent/mode

SEP="${C_SEP} · ${C_RESET}"
PARTS=()

# 1. Model + effort
if [ -n "$MODEL" ]; then
  MODEL_LABEL="$MODEL"
  if [ -n "$EFFORT" ]; then
    # Avoid duplicating effort if display_name already includes it (e.g. "(High)")
    if ! printf '%s' "$MODEL" | grep -qi "$EFFORT"; then
      MODEL_LABEL="${MODEL} ${EFFORT}"
    fi
  fi
  PARTS+=("${C_MODEL}${MODEL_LABEL}${C_RESET}")
fi

# 2. Context % used & % left (defaults to 0% used / 100% left at session start)
USED_INT=""
REM_INT=""
if [ -n "$USED_PCT" ]; then
  USED_INT="$(awk -v v="$USED_PCT" 'BEGIN { v = int(v + 0.5); if (v < 0) v = 0; if (v > 100) v = 100; printf "%d", v }')"
elif [ "${WIN_SIZE:-0}" -gt 0 ] 2>/dev/null; then
  CUR_SUM=$(( CUR_IN + CUR_CACHE_CREATE + CUR_CACHE_READ ))
  [ "$CUR_SUM" -eq 0 ] && CUR_SUM="$CUR_TOT"
  [ "$CUR_SUM" -eq 0 ] && CUR_SUM=$(( TOT_IN + TOT_OUT ))
  USED_INT="$(awk -v u="$CUR_SUM" -v w="$WIN_SIZE" 'BEGIN { v = int((u * 100.0 / w) + 0.5); if (v < 0) v = 0; if (v > 100) v = 100; printf "%d", v }')"
else
  USED_INT="0"
fi

if [ -n "$REM_PCT" ]; then
  REM_INT="$(awk -v v="$REM_PCT" 'BEGIN { v = int(v + 0.5); if (v < 0) v = 0; if (v > 100) v = 100; printf "%d", v }')"
else
  REM_INT=$(( 100 - USED_INT ))
fi

PARTS+=("${C_CTX}Context ${USED_INT}% used${C_RESET}")
PARTS+=("${C_CTX}Context ${REM_INT}% left${C_RESET}")

# 3. Context window size (e.g. 1M window, 475K window, 200K window)
if [ "${WIN_SIZE:-0}" -gt 0 ] 2>/dev/null; then
  if [ "$WIN_SIZE" -ge 1000000 ]; then
    if [ $(( WIN_SIZE % 1048576 )) -eq 0 ]; then
      WIN_LABEL="$(( WIN_SIZE / 1048576 ))M window"
    elif [ $(( WIN_SIZE % 1000000 )) -eq 0 ]; then
      WIN_LABEL="$(( WIN_SIZE / 1000000 ))M window"
    else
      WIN_LABEL="$(awk -v w="$WIN_SIZE" 'BEGIN { s = sprintf("%.1f", w / 1000000.0); sub(/\.0$/, "", s); printf "%sM window", s }')"
    fi
  elif [ "$WIN_SIZE" -ge 1000 ]; then
    WIN_LABEL="$(( (WIN_SIZE + 500) / 1000 ))K window"
  else
    WIN_LABEL="${WIN_SIZE} window"
  fi
  PARTS+=("${C_WIN}${WIN_LABEL}${C_RESET}")
fi

# 4. Current folder (with ~ replacing $HOME)
if [ -n "$DIR" ]; then
  DISPLAY_DIR="$DIR"
  if [ -n "${HOME:-}" ] && [ "$DISPLAY_DIR" = "$HOME" ]; then
    DISPLAY_DIR="~"
  elif [ -n "${HOME:-}" ] && [[ "$DISPLAY_DIR" == "$HOME/"* ]]; then
    DISPLAY_DIR="~/${DISPLAY_DIR#"$HOME/"}"
  fi
  PARTS+=("${C_DIR}${DISPLAY_DIR}${C_RESET}")

  # 5. Git branch (only if inside a git repository)
  if [ -d "$DIR" ] && command -v git >/dev/null 2>&1; then
    GIT_BRANCH="$(git -C "$DIR" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
    if [ -n "$GIT_BRANCH" ]; then
      PARTS+=("${C_GIT}${GIT_BRANCH}${C_RESET}")
    fi
  fi
fi

# 6. Optional agent / mode metadata if provided by the CLI payload
if [ -n "$AGENT_NAME" ] && [ -n "$MODE_NAME" ]; then
  PARTS+=("${C_META}${AGENT_NAME} [${MODE_NAME}]${C_RESET}")
elif [ -n "$MODE_NAME" ]; then
  PARTS+=("${C_META}[${MODE_NAME}]${C_RESET}")
elif [ -n "$AGENT_NAME" ]; then
  PARTS+=("${C_META}${AGENT_NAME}${C_RESET}")
fi

# Join segments with the dot separator
OUT=""
for part in "${PARTS[@]}"; do
  if [ -z "$OUT" ]; then
    OUT="$part"
  else
    OUT="${OUT}${SEP}${part}"
  fi
done

printf '%s\n' "$OUT"
