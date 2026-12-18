#!/usr/bin/env bash
# Seed environment-agnostic workspace rules, onboarding guide, .txt mirrors, and templates
# into gemini-workspace so all web AI apps and shared Google accounts follow the same contract.

seed_one_file() {
  local src="$1"
  local rel_dst="$2"
  local force="$3"
  local root=""

  if root="$(active_local_root)"; then
    local dst="$root/$rel_dst"
    if [[ -e "$dst" && "$force" -eq 0 ]]; then
      echo "seed-rules: exists (skipped, use --force to overwrite): $rel_dst"
      return 0
    fi
    atomic_write_file "$dst" "$(cat "$src")"$'\n'
    echo "seed-rules: wrote $rel_dst"
  else
    require_alias
    if [[ "$force" -eq 0 ]] && rclone_safe lsf "${GDRIVE_ALIAS}:${rel_dst}" 2>/dev/null | grep -q .; then
      echo "seed-rules: exists on remote (skipped, use --force to overwrite): $rel_dst"
      return 0
    fi
    rclone_safe copyto "$src" "${GDRIVE_ALIAS}:${rel_dst}"
    echo "seed-rules: uploaded $rel_dst"
  fi
}

cmd_seed_rules() {
  local force=0
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --force) force=1; shift ;;
      *) die "seed-rules: unknown option: $1" ;;
    esac
  done

  local tpl_root="$GDRIVE_LIB_HOME/templates/workspace"
  [[ -d "$tpl_root" ]] || die "templates directory not found: $tpl_root"

  seed_one_file "$tpl_root/00_RULES.md" "00_RULES.md" "$force"
  seed_one_file "$tpl_root/00_RULES.md" "00_RULES.txt" "$force"
  seed_one_file "$tpl_root/00_START_HERE.md" "00_START_HERE.md" "$force"
  seed_one_file "$tpl_root/00_START_HERE.md" "00_START_HERE.txt" "$force"

  local f rel
  while IFS= read -r f; do
    rel="${f#"$tpl_root"/}"
    seed_one_file "$f" "$rel" "$force"
  done < <(find "$tpl_root/01_prompts/templates" -type f ! -name '.*' | LC_ALL=C sort)

  if [[ -f "$tpl_root/01_prompts/templates/WEB_SKILLS_SPEC.md" ]]; then
    seed_one_file "$tpl_root/01_prompts/templates/WEB_SKILLS_SPEC.md" "01_prompts/templates/WEB_SKILLS_SPEC.txt" "$force"
  fi

  if [[ -d "$tpl_root/01_prompts/playbooks" ]]; then
    while IFS= read -r f; do
      rel="${f#"$tpl_root"/}"
      seed_one_file "$f" "$rel" "$force"
    done < <(find "$tpl_root/01_prompts/playbooks" -type f ! -name '.*' | LC_ALL=C sort)
  fi
}
