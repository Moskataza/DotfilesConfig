#!/usr/bin/env bash
# Package cross-account handoff .txt mirrors and validate 04_skills/<name>/ bundles.

MAX_SKILL_FILES=10
MAX_FILE_BYTES=$((100 * 1024 * 1024))

cmd_pack() {
  local mode="project"
  local target=""

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --skill) mode="skill"; shift ;;
      --project) mode="project"; shift ;;
      -*) die "pack: unknown option: $1" ;;
      *) target="$1"; shift ;;
    esac
  done

  [[ -n "$target" ]] || die "usage: gdrive-lib pack [--skill] <slug>"
  validate_slug "$target"

  local root
  root="$(active_local_root)" || die "pack requires mounted workspace (run: gdrive-lib mount)"

  if [[ "$mode" == "project" ]]; then
    local pdir="$root/03_projects/$target"
    local src="$pdir/CONTEXT.md"
    local dst="$pdir/CONTEXT.handoff.txt"
    [[ -f "$src" ]] || die "missing canonical context file: $src"

    local now body header
    now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    header="# Cross-Account Handoff Mirror (generated from 03_projects/$target/CONTEXT.md at $now)"$'\n'"# Safe to attach via Gemini Web 'Add from Google Drive'."$'\n\n'
    body="$(cat "$src")"
    atomic_write_file "$dst" "${header}${body}"$'\n'
    echo "Packed project handoff mirror: $dst"
    return 0
  fi

  # Skill bundle mode: validate <= 10 files (including SKILL.bundle.txt), <= 100 MB each, BEFORE writing.
  local sdir="${root%/}/04_skills/$target"
  [[ -d "$sdir" ]] || die "skill directory not found: $sdir"

  local count=0 size f has_skill_md=0
  [[ -f "$sdir/SKILL.md" ]] && has_skill_md=1

  while IFS= read -r f; do
    if (( has_skill_md == 1 )) && [[ "$f" == "$sdir/SKILL.bundle.txt" ]]; then
      continue
    fi
    count=$((count + 1))
    size="$(stat -L -c%s "$f" 2>/dev/null || wc -c < "$f")"
    if (( size > MAX_FILE_BYTES )); then
      die "file exceeds 100MB Gemini web limit ($size bytes): $f"
    fi
  done < <(find -L "$sdir" -type f ! -name '.*')

  local final_count="$count"
  if (( has_skill_md == 1 )); then
    final_count=$((count + 1))
  fi

  if (( final_count == 0 )); then
    die "skill directory is empty: $sdir"
  fi
  if (( final_count > MAX_SKILL_FILES )); then
    if (( has_skill_md == 1 )) && [[ -f "$sdir/SKILL.bundle.txt" ]]; then
      rm -f "$sdir/SKILL.bundle.txt"
    fi
    die "skill bundle '$target' would have $final_count files including SKILL.bundle.txt (exceeds Gemini web 10-file limit); consolidate files in $sdir"
  fi

  if (( has_skill_md == 1 )); then
    local now header body
    now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    header="# Skill Bundle Mirror (generated from 04_skills/$target/SKILL.md at $now)"$'\n\n'
    body="$(cat "$sdir/SKILL.md")"
    atomic_write_file "$sdir/SKILL.bundle.txt" "${header}${body}"$'\n'
    size="$(stat -c%s "$sdir/SKILL.bundle.txt" 2>/dev/null || wc -c < "$sdir/SKILL.bundle.txt")"
    if (( size > MAX_FILE_BYTES )); then
      rm -f "$sdir/SKILL.bundle.txt"
      die "generated SKILL.bundle.txt exceeds 100MB Gemini web limit ($size bytes)"
    fi
  fi

  echo "PASS: skill bundle '$target' ready ($final_count/$MAX_SKILL_FILES files, all <= 100MB)"
}
