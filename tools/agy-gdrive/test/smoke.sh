#!/usr/bin/env bash
# End-to-end smoke test for gdrive-lib using an isolated temp rclone config and local backend.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

export RCLONE_CONFIG="$TMP_ROOT/rclone.conf"
export GDRIVE_BASE_REMOTE="mockdrive"
export GDRIVE_ALIAS="ai-drive-test"
export GDRIVE_LOCAL_OVERRIDE="$TMP_ROOT/remote/gemini-workspace"

# Create a local mock base remote pointing at $TMP_ROOT/remote (simulates full gdrive:)
mkdir -p "$TMP_ROOT/remote/gemini-workspace" "$TMP_ROOT/remote/outside-folder"
printf 'hello outside gdrive\n' > "$TMP_ROOT/remote/outside-folder/note.txt"
rclone config create mockdrive alias remote="$TMP_ROOT/remote" >/dev/null

CLI="$REPO_DIR/bin/gdrive-lib"

echo "[1/12] init (idempotent twice + auto seed-rules including playbooks & WEB_SKILLS_SPEC)"
"$CLI" init --remote mockdrive --root gemini-workspace
"$CLI" init --remote mockdrive --root gemini-workspace
for d in 01_prompts 02_inbox 03_projects 04_skills 05_gdocs_quarantine 99_archive; do
  [[ -d "$GDRIVE_LOCAL_OVERRIDE/$d" ]] || { echo "FAIL: missing dir $d"; exit 1; }
done
for f in 00_RULES.md 00_RULES.txt 00_START_HERE.md 00_START_HERE.txt \
         01_prompts/templates/WEB_APP_SYSTEM_PROMPT.txt \
         01_prompts/templates/PROJECT_CONTEXT_TEMPLATE.md \
         01_prompts/templates/TASKS_TEMPLATE.md \
         01_prompts/templates/ACCOUNT_STATE_TEMPLATE.md \
         01_prompts/templates/MASTERY_TEMPLATE.md \
         01_prompts/templates/WEB_SKILLS_SPEC.md \
         01_prompts/templates/WEB_SKILLS_SPEC.txt \
         01_prompts/templates/LOG_ENTRY_TEMPLATE.md \
         01_prompts/playbooks/deep-research-wiki.md \
         01_prompts/playbooks/longform-canvas.md \
         01_prompts/playbooks/multimodal-corpus.md \
         01_prompts/playbooks/socratic-tutoring.md \
         01_prompts/playbooks/architecture-redteam.md; do
  [[ -f "$GDRIVE_LOCAL_OVERRIDE/$f" ]] || { echo "FAIL: missing seeded file $f"; exit 1; }
done

echo "[2/10] seed-rules --force"
seed_out="$("$CLI" seed-rules --force)"
printf '%s\n' "$seed_out" | grep -q "00_RULES.txt"

echo "[3/10] inbox triage & append-only naming"
cat <<'EOF' > "$GDRIVE_LOCAL_OVERRIDE/02_inbox/voyager-export.md"
---
project: demo-proj
account: acc1
kind: export
source_url: https://gemini.google.com/app/test
updated: 2026-12-17
status: active
---
# Findings
Sample exported content.
EOF
"$CLI" inbox --list | grep -q "02_inbox/voyager-export.md"
"$CLI" inbox --file "voyager-export.md" --project "demo-proj" --account "acc1" --topic "research"
ls "$GDRIVE_LOCAL_OVERRIDE/03_projects/demo-proj/logs/" | grep -q "_research_acc1.md"

echo "[4/10] project handoff pack (.txt mirror)"
cat <<'EOF' > "$GDRIVE_LOCAL_OVERRIDE/03_projects/demo-proj/CONTEXT.md"
---
project: demo-proj
account: local-agent
kind: handoff
updated: 2026-12-17
status: active
---
# Demo Context
Ready for Account B.
EOF
"$CLI" pack demo-proj
grep -q "Ready for Account B." "$GDRIVE_LOCAL_OVERRIDE/03_projects/demo-proj/CONTEXT.handoff.txt"

echo "[5/10] skill bundle pack (<=10 files pass, >10 files fail cleanly without dirty bundle)"
mkdir -p "$GDRIVE_LOCAL_OVERRIDE/04_skills/web-research"
printf '# Web Research Skill\nUse verified links.\n' > "$GDRIVE_LOCAL_OVERRIDE/04_skills/web-research/SKILL.md"
for i in $(seq 1 8); do
  printf 'ref %s\n' "$i" > "$GDRIVE_LOCAL_OVERRIDE/04_skills/web-research/ref${i}.txt"
done
"$CLI" pack --skill web-research
[[ -f "$GDRIVE_LOCAL_OVERRIDE/04_skills/web-research/SKILL.bundle.txt" ]]

mkdir -p "$GDRIVE_LOCAL_OVERRIDE/04_skills/too-many"
printf '# Too Many\n' > "$GDRIVE_LOCAL_OVERRIDE/04_skills/too-many/SKILL.md"
for i in $(seq 1 10); do
  printf 'file %s\n' "$i" > "$GDRIVE_LOCAL_OVERRIDE/04_skills/too-many/f${i}.txt"
done
if "$CLI" pack --skill too-many >/dev/null 2>&1; then
  echo "FAIL: expected pack --skill too-many to fail on 11 files (including SKILL.bundle.txt)"
  exit 1
fi
[[ ! -e "$GDRIVE_LOCAL_OVERRIDE/04_skills/too-many/SKILL.bundle.txt" ]] || { echo "FAIL: dirty SKILL.bundle.txt left behind"; exit 1; }
rm -rf "$GDRIVE_LOCAL_OVERRIDE/04_skills/too-many"

echo "[6/10] index --write (both .md and .txt mirrors, no self-index)"
"$CLI" index --write
grep -q "03_projects/demo-proj/CONTEXT.md" "$GDRIVE_LOCAL_OVERRIDE/00_INDEX.md"
grep -q "00_RULES.md" "$GDRIVE_LOCAL_OVERRIDE/00_INDEX.md"
cmp -s "$GDRIVE_LOCAL_OVERRIDE/00_INDEX.md" "$GDRIVE_LOCAL_OVERRIDE/00_INDEX.txt" || { echo "FAIL: 00_INDEX.txt mirror mismatch"; exit 1; }
if grep -q "00_INDEX.txt" "$GDRIVE_LOCAL_OVERRIDE/00_INDEX.md"; then
  echo "FAIL: 00_INDEX.txt indexed itself"
  exit 1
fi

echo "[7/10] safe archive (default cleanup)"
"$CLI" archive "03_projects/demo-proj/CONTEXT.handoff.txt"
[[ ! -e "$GDRIVE_LOCAL_OVERRIDE/03_projects/demo-proj/CONTEXT.handoff.txt" ]]
find "$GDRIVE_LOCAL_OVERRIDE/99_archive" -name "CONTEXT.handoff.txt" | grep -q "CONTEXT.handoff.txt"

echo "[8/10] rc safe ops (ai-drive + full gdrive scope) & destructive block"
"$CLI" rc --scope gdrive lsf "outside-folder" | grep -q "note.txt"
"$CLI" rc --scope gdrive cat "outside-folder/note.txt" | grep -q "hello outside gdrive"
if "$CLI" rc delete "00_RULES.md" >/dev/null 2>&1; then
  echo "FAIL: rc must reject destructive 'delete' subcommand"
  exit 1
fi

echo "[9/10] delete confirmation gate (dry-run exits 2; --confirm-delete deletes)"
set +e
"$CLI" delete --scope gdrive "outside-folder/note.txt" >/dev/null 2>&1
rc_code=$?
set -e
[[ "$rc_code" -eq 2 ]] || { echo "FAIL: expected exit code 2 for dry-run delete, got $rc_code"; exit 1; }
[[ -f "$TMP_ROOT/remote/outside-folder/note.txt" ]] || { echo "FAIL: dry-run deleted file!"; exit 1; }

"$CLI" delete --scope gdrive "outside-folder/note.txt" --confirm-delete
[[ ! -e "$TMP_ROOT/remote/outside-folder/note.txt" ]] || { echo "FAIL: confirmed delete did not remove file"; exit 1; }

echo "[10/12] dedupe & doctor"
"$CLI" dedupe >/dev/null
"$CLI" doctor

echo "[11/14] project lifecycle: auto-numbered init (01_atlas-rfc), per-account state split, playbook, status"
"$CLI" project init "atlas-rfc" --title "Atlas & RFC" --playbook "architecture-redteam" --account "acc1"
for sub in src/code src/writing docs refs logs outputs states; do
  [[ -d "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/$sub" ]] || { echo "FAIL: missing project subdir $sub"; exit 1; }
done
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md" ]]
grep -q '^title: Atlas & RFC$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/TASKS.md" ]]
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/states/acc1.md" ]]
[[ ! -d "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/learning" ]] || { echo "FAIL: learning/ must not exist unless mastery enabled"; exit 1; }

# Seed real user content in src/, docs/, outputs/, and CONTEXT.md to verify Mastery Mode is strictly additive.
printf 'export const v = 1;\n' > "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/src/code/index.ts"
printf '# Atlas Docs\nInitial architecture.\n' > "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/docs/ARCHITECTURE.md"
printf '# ADR-001\nUse flat YAML.\n' > "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/outputs/ADR-001.md"
printf '\n## Custom User Section\nKeep this untouched forever.\n' >> "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"

# Add second family account state (auditor) without touching acc1.md
acc1_hash_before="$(sha256sum "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/states/acc1.md" | awk '{print $1}')"
"$CLI" project account "01_atlas-rfc" --account "acc2" --role "auditor"
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/states/acc2.md" ]]
grep -q '^role: auditor$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/states/acc2.md"
acc1_hash_after="$(sha256sum "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/states/acc1.md" | awk '{print $1}')"
[[ "$acc1_hash_before" == "$acc1_hash_after" ]] || { echo "FAIL: acc1.md was modified when adding acc2"; exit 1; }

"$CLI" project playbook "01_atlas-rfc" --set "longform-canvas"
grep -q '^playbook: longform-canvas$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"
"$CLI" project status "01_atlas-rfc" | grep -q "acc2 (role=auditor)"

echo "[12/14] project mastery (strictly additive) & project archive (retro guard)"
"$CLI" project mastery "01_atlas-rfc" --enable
"$CLI" project mastery "01_atlas-rfc" --stage 2
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/learning/MASTERY.md" ]]
[[ -d "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/learning/attempts" ]]
[[ -d "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/learning/audits" ]]
grep -q '^mastery_mode: true$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"
grep -q '^mastery_stage: 2$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"
grep -q '^mastery_stage: 2$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/learning/MASTERY.md"
grep -q 'Keep this untouched forever.' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"
grep -q 'export const v = 1;' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/src/code/index.ts"
grep -q 'Initial architecture.' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/docs/ARCHITECTURE.md"
grep -q 'Use flat YAML.' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/outputs/ADR-001.md"
"$CLI" project mastery "01_atlas-rfc" --disable
grep -q '^mastery_mode: false$' "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/CONTEXT.md"
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/learning/MASTERY.md" ]]

# Archive guard: fails without retro, succeeds with retro
if "$CLI" project archive "01_atlas-rfc" >/dev/null 2>&1; then
  echo "FAIL: project archive should require retro without --force"
  exit 1
fi
printf '# Retro\nLearned a lot.\n' > "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc/logs/2026-12-18_retro_acc1.md"
"$CLI" project archive "01_atlas-rfc"
[[ ! -d "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_atlas-rfc" ]]
find "$GDRIVE_LOCAL_OVERRIDE/99_archive" -path "*/03_projects/01_atlas-rfc/CONTEXT.md" | grep -q "CONTEXT.md"

echo "[13/14] project sync-repo (CODEBASE_FACTS.md, src/code & src/writing, boundary secret guard)"
MOCK_REPO="$TMP_ROOT/mock-repo"
mkdir -p "$MOCK_REPO/docs" "$MOCK_REPO/scripts" "$MOCK_REPO/notes"
printf '# Mock Repo\nGround truth README.\n' > "$MOCK_REPO/README.md"
printf '# Arch\nDetails.\n' > "$MOCK_REPO/docs/arch.md"
printf 'echo hello\n' > "$MOCK_REPO/scripts/run.sh"
printf 'SECRET_KEY=topsecret\n' > "$MOCK_REPO/scripts/.env"
printf 'PRIVATE KEY\n' > "$MOCK_REPO/scripts/id_rsa"
printf '# Draft Outline\nChapter 1.\n' > "$MOCK_REPO/notes/outline.md"
ln -s /etc/hosts "$MOCK_REPO/scripts/escape-link"

"$CLI" project init "01_sync-demo" --title "Sync Demo" --playbook "architecture-redteam" --account "acc1"
"$CLI" project sync-repo "01_sync-demo" --from "$MOCK_REPO" --category code --include scripts
"$CLI" project sync-repo "01_sync-demo" --from "$MOCK_REPO" --category writing --include notes/outline.md

[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/CODEBASE_FACTS.md" ]]
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/repo/README.md" ]]
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/repo/docs/arch.md" ]]
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/src/code/scripts/run.sh" ]]
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/src/writing/notes/outline.md" ]]
[[ ! -e "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/src/code/scripts/.env" ]] || { echo "FAIL: .env leaked into Drive!"; exit 1; }
[[ ! -e "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/src/code/scripts/id_rsa" ]] || { echo "FAIL: id_rsa leaked into Drive!"; exit 1; }
[[ ! -e "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/src/code/scripts/escape-link" ]] || { echo "FAIL: symlink leaked into Drive!"; exit 1; }
grep -q "kind: codebase_facts" "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/CODEBASE_FACTS.md"

echo "[14/14] autosync engine (sync-repo fingerprint skip, copy-pull, bisync)"
export GDRIVE_AUTOSYNC_CONFIG="$TMP_ROOT/sync-routes.tsv"
export GDRIVE_AUTOSYNC_STATE="$TMP_ROOT/autosync-state"
PULL_DIR="$TMP_ROOT/local-pull"
BISYNC_DIR="$TMP_ROOT/local-bisync"
mkdir -p "$BISYNC_DIR"
printf '# Web Output\nFrom Gemini Web.\n' > "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/outputs/web-doc.md"
printf '# Shared Draft\nFrom local.\n' > "$BISYNC_DIR/shared.md"

"$CLI" autosync add "01_sync-demo" --mode sync-repo --local "$MOCK_REPO" --category code --include scripts
"$CLI" autosync add "01_sync-demo" --mode copy-pull --local "$PULL_DIR" --remote "03_projects/01_sync-demo/outputs"
"$CLI" autosync add "01_sync-demo" --mode bisync --local "$BISYNC_DIR" --remote "03_projects/01_sync-demo/src/writing"
"$CLI" autosync run
run2_out="$("$CLI" autosync run)"
printf '%s\n' "$run2_out" | grep -q "unchanged (skipped)"
[[ -f "$PULL_DIR/web-doc.md" ]]
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/src/writing/shared.md" ]]
[[ -f "$BISYNC_DIR/notes/outline.md" ]]

echo "[15/16] autosync set-access & SYNC_POLICY.md generation"
"$CLI" autosync set-access "01_sync-demo" --path "src/writing" --owner shared --local "$BISYNC_DIR"
[[ -f "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/SYNC_POLICY.md" ]]
grep -q "kind: sync_policy" "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/SYNC_POLICY.md"
grep -q "src/writing.*Shared.*Read-write" "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/SYNC_POLICY.md"
"$CLI" autosync set-access "01_sync-demo" --path "src/writing" --owner locked
! grep -q "src/writing.*Shared" "$GDRIVE_LOCAL_OVERRIDE/03_projects/01_sync-demo/docs/SYNC_POLICY.md"

echo "[16/16] gdrive-help skill (Local + Web, how/why/teach, valid links)"
HELP_SKILL="$REPO_DIR/plugin/skills/gdrive-help/SKILL.md"
MODE_SKILL="$REPO_DIR/plugin/skills/gdrive-mode/SKILL.md"
WEB_SPEC_TXT="$GDRIVE_LOCAL_OVERRIDE/01_prompts/templates/WEB_SKILLS_SPEC.txt"
[[ -f "$HELP_SKILL" ]]
grep -q '^name: gdrive-help$' "$HELP_SKILL"
grep -q '^description:' "$HELP_SKILL"
grep -q 'Local Track' "$HELP_SKILL"
grep -q 'Web Track' "$HELP_SKILL"
grep -q '### `how`' "$HELP_SKILL"
grep -q '### `why`' "$HELP_SKILL"
grep -q '### `teach`' "$HELP_SKILL"
grep -q '`gdrive-help`' "$MODE_SKILL"
grep -q '## Skill 7: `gdrive-help`' "$WEB_SPEC_TXT"
grep -q 'Web Track' "$WEB_SPEC_TXT"
grep -q 'Local Track' "$WEB_SPEC_TXT"
while IFS= read -r rel_link; do
  [[ -f "$REPO_DIR/plugin/skills/gdrive-help/$rel_link" ]] || { echo "FAIL: broken skill link $rel_link"; exit 1; }
done < <(grep -oE '\.\./[a-z0-9-]+/SKILL\.md' "$HELP_SKILL" | sort -u)

echo "ALL 16 SMOKE TESTS PASSED"
