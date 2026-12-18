---
name: gdrive-help
description: "Guides users through agy-gdrive (local CLI + plugin) and gemini-workspace (Gemini Web), with built-in how, why, and teach modes. Use for /gdrive-help, 'how does X work', 'why is X designed this way', 'teach me X', or picking the right local or web workflow."
---

# GDrive Help (Local + Web)

Answer the user's question about `agy-gdrive` (local) or `gemini-workspace` (Gemini Web), give at most one copy-pasteable prompt or command, and cite the source file the answer came from.

For a help, `how`, `why`, or `teach` question, **do not mutate files or run state-changing commands**. The user asked to understand or choose a workflow. Let them send the command or prompt.

A message that asks for work (for example, "sync `01_dotfiles` now" or "archive this folder") is not a help question. Route it to [`gdrive-mode`](../gdrive-mode/SKILL.md) and do the work there.

## 1. Identify Track and Mode

Infer both dimensions from the user's message:

1. **Track (Local vs Web)**:
   - **Local (`agy-gdrive`)**: `gdrive-lib` CLI, `rclone`, FUSE mount, `autosync` (`sync-repo`, `copy-push`, `copy-pull`, `bisync`), `systemd --user` timer, `set-access` / `SYNC_POLICY.md`, isolated `~/.agy-profiles/gdrive` profile, or local repo grounding.
   - **Web (`Gemini Web`)**: `gdrive-mode` Gemini Skill, `WEB_SKILLS_SPEC.txt`, Google Docs Markdown Mode, cross-account Family handoff, Turn-1 Read-Verify-Act check, 5 long-horizon playbooks, additive Mastery Mode, or clean-room audits.
   - **Both**: Cross-boundary flows such as Local `sync-repo` to Drive -> Web editing `outputs/` -> Local `copy-pull`, or changing permissions with `autosync set-access` so Web obeys `docs/SYNC_POLICY.md`.
2. **Mode**:
   - **Guide / Pick a workflow** (default): Point to the right command or Web Skill and give one example prompt or command.
   - **`how`**: Explain current runtime behavior, data flow, or where a file/rule belongs.
   - **`why`**: Explain design rationale, constraints, and tradeoffs from the durable record.
   - **`teach`**: Combine `how` and `why` into one plain-language explanation at the user's pace.

If the user's question is too vague to tell what they need, ask one short multiple-choice question with these options, then answer only what they pick:
- Local setup, CLI commands, and auto-sync (`agy-gdrive`)
- Gemini Web setup, cross-account handoff, and playbooks (`gemini-workspace`)
- Explain how a mechanism works (`how`)
- Explain why a rule or architecture exists (`why`)
- Teach me a workflow plainly (`teach`)
- Fix something that went wrong (mount, sync, permissions, or Web handoff)

Always read the real source file before answering. Never guess from memory when the repo or workspace file is on disk.

---

## 2. Mode Rules (`how`, `why`, `teach`)

### `how` (Mechanism, Flow, Placement)
- Read the actual implementation or spec before answering:
  - Local sources: `~/tools/agy-gdrive/bin/gdrive-lib`, `~/tools/agy-gdrive/lib/{rclone-guard,mount,index,pack,seed,project,autosync}.sh`, `~/tools/agy-gdrive/config/sync-routes.tsv`, `~/tools/agy-gdrive/plugin/skills/*/SKILL.md`.
  - Web sources: `~/tools/agy-gdrive/templates/workspace/00_RULES.md`, `00_START_HERE.md`, `01_prompts/templates/WEB_SKILLS_SPEC.md`, and the target project's `CONTEXT.md`, `TASKS.md`, `docs/SYNC_POLICY.md`.
- Walk through the concrete path from trigger to effect, naming exact files, subcommands, and boundaries.
- For placement questions ("where should this file live?"), check `00_RULES.md` and `docs/SYNC_POLICY.md` and name the exact directory and owner.

### `why` (Design Rationale from the Record)
- Answer from the durable record, not speculation. Check:
  - Local record: `git log` in `~/tools/agy-gdrive` (if a git repo), `00_RULES.md`, `plugin/rules/AGENTS.md`, `plugin/skills/principle-*/SKILL.md`, and project `CONTEXT.md` (**Settled Decisions** and **Dead Ends & Rejections**) + `logs/`.
  - Web record: `00_RULES.md`, `00_START_HERE.md`, `WEB_SKILLS_SPEC.md`, and project `CONTEXT.md` / `logs/`.
- Cite the exact file or decision entry. Mark any inference explicitly as an inference, and state clearly what the record does not answer.

### `teach` (Plain-Language Walkthrough)
- Combine `how` (mechanism) and `why` (motivation) into one clear explanation tailored to what the user is trying to do.
- Start with a plain 1-2 sentence definition, then tie it directly to their workspace (for example, `01_dotfiles` or `ai-drive:`).
- Skip what the user already knows from the conversation. Put depth where their question sits.
- Build up diagrams step by step. For any flow with 3 or more moving parts, draw a short sequence of small Mermaid diagrams that add one part at a time instead of one crowded all-at-once diagram.
- Keep it conversational, not a lecture or quiz. No framing labels ("at its core", "TL;DR", "key takeaway"), no pop quizzes, and no wall of text. Stop after the smallest complete explanation and offer to go deeper on `how` or `why`.

---

## 3. Local Track (`agy-gdrive` CLI & Plugin)

| The user wants to | Skill / Command | Source |
| :--- | :--- | :--- |
| Let the agent route any Drive task in plain language | [`gdrive-mode`](../gdrive-mode/SKILL.md) | `plugin/skills/gdrive-mode/SKILL.md` |
| Install or reinstall isolated profile (`~/.agy-profiles/gdrive`) | `~/tools/agy-gdrive/bin/install.sh` | `bin/install.sh` |
| Initialize `ai-drive:` alias, folders, and shared rules | `gdrive-lib init` / `gdrive-lib seed-rules --force` | `bin/gdrive-lib`, `lib/seed.sh` |
| Mount, unmount, or check workspace health | `gdrive-lib mount`, `gdrive-lib doctor`, `gdrive-lib index --write` | `lib/mount.sh`, `lib/index.sh` |
| Create or inspect a numbered project (`03_projects/<NN>_<slug>/`) | `gdrive-lib project init <slug> ...`, `gdrive-lib project status` | `lib/project.sh` |
| Sync local repo facts & curated `src/code/` or `src/writing/` | `gdrive-lib project sync-repo <NN>_<slug> --from <path> ...` | `lib/project.sh` |
| Configure automatic background sync (`systemd --user` 5m timer) | `gdrive-lib autosync add|list|run|install|status` | `lib/autosync.sh` |
| Change directory read/write ownership and publish `SYNC_POLICY.md` | `gdrive-lib autosync set-access <NN>_<slug> --path <dir> --owner local\|web\|shared\|locked` | `lib/autosync.sh` |
| Add a Family reviewer/auditor account or enable Mastery Mode | `gdrive-lib project account ...`, `gdrive-lib project mastery ...` | `lib/project.sh` |
| Pack a handoff mirror or validate a `04_skills/` bundle | [`gdrive-handoff`](../gdrive-handoff/SKILL.md), [`gdrive-skill-pack`](../gdrive-skill-pack/SKILL.md) | `lib/pack.sh` |
| Triage `02_inbox/` or access files across full `gdrive:` | [`gdrive-librarian`](../gdrive-librarian/SKILL.md), `gdrive-lib rc --scope gdrive ...` | `lib/rclone-guard.sh` |
| Safely archive or permanently delete (dry-run + confirmation) | `gdrive-lib archive <path>`, `gdrive-lib delete <path>` | `../principle-safe-archive-only/SKILL.md` |

Local troubleshooting quick checks:
- **Stale FUSE mount (`transport endpoint is not connected`)**: run `gdrive-lib mount --unmount` (or `fusermount -uz ~/tools/agy-gdrive/gdrive-lib`), then `gdrive-lib mount`. Note `autosync` runs mountless via direct `rclone` and does not need FUSE mounted.
- **Duplicate filenames on Drive**: run `gdrive-lib dedupe` (dry-run), then `gdrive-lib dedupe --apply` after reviewing.
- **Auto-sync not firing**: check `gdrive-lib autosync status` and `systemctl --user status agy-gdrive-autosync.timer`.
- **Profile isolation check**: `agy-gdrive` lives only in `~/.agy-profiles/gdrive`; never copy it into `~/.agy-profiles/matt` or `~/.gemini/config/`.

---

## 4. Web Track (`Gemini Web` + Shared `gemini-workspace`)

| The user wants to | Web Skill (in `WEB_SKILLS_SPEC.md`) | Drive Files Involved |
| :--- | :--- | :--- |
| One-time setup of `gdrive-mode` in Gemini Web | Attach `WEB_SKILLS_SPEC.txt` and ask Gemini to create `gdrive-mode` | `01_prompts/templates/WEB_SKILLS_SPEC.txt`, `00_RULES.txt`, `00_INDEX.txt` |
| Resume or work on any project in plain language | Skill 1: `gdrive-mode` (zero-ceremony auto-discovery) | `00_INDEX.txt`, `03_projects/<NN>_<slug>/CONTEXT.md`, `docs/SYNC_POLICY.md` |
| Hand off to another Family account (with Turn-1 check) | Skill 2: `project-handoff` | `CONTEXT.md`, `TASKS.md`, `states/<acc>.md` |
| Run a `> 5h` structured workflow (5 playbooks) | Skill 3: `playbook-runner` | `01_prompts/playbooks/*.md`, `refs/`, `outputs/` |
| Master a specific project (3-stage scaffold removal) | Skill 4: `mastery-coach` (strictly additive) | `03_projects/<NN>_<slug>/learning/MASTERY.md` |
| Run an unbiased cross-account review or Stage 3 audit | Skill 5: `clean-room-auditor` | `states/<auditor>.md`, `learning/audits/` |
| Start a brand-new numbered project purely from Web | Skill 6: `project-bootstrap` | `00_INDEX.txt`, `01_prompts/templates/PROJECT_CONTEXT_TEMPLATE.md` |
| Ask how/why/teach or get Web usage guidance in Gemini Web | Skill 7: `gdrive-help` | `00_RULES.txt`, `00_START_HERE.txt`, `WEB_SKILLS_SPEC.txt` |

Web troubleshooting quick checks:
- **Edit `.md` directly in Drive**: open the `.md` file in Google Docs Markdown Mode and use Gemini in Google Docs. Never create Google Docs Document Tabs inside handoff files because Gemini truncates sub-tabs.
- **Web says a folder is read-only**: check `03_projects/<NN>_<slug>/docs/SYNC_POLICY.md`. Local-owned paths (`src/code/`, `docs/repo/`, `docs/CODEBASE_FACTS.md`) are read-only on Web until changed locally with `gdrive-lib autosync set-access`.
- **Incoming account skips reading and starts guessing**: tell it to follow Skill 2 (`project-handoff`) and complete the Turn-1 Relay Comprehension Check (echo `handoff_id` and `updated_at`) before writing.
- **Web rules feel stale after a local update**: run `gdrive-lib seed-rules --force && gdrive-lib index --write` locally so Drive `.txt` mirrors refresh.

---

## 5. Reply Contract

- Lead directly with the answer (clear whether it applies to Local, Web, or Both).
- Give at most one copy-pasteable command or prompt in a code block.
- Cite the exact file path(s) the answer came from.
- Keep it concise unless the user asked for a full map or a deeper `teach` walkthrough.
