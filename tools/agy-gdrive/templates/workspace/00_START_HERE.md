# Welcome to `gemini-workspace` (Family Cross-Account Guide)

This shared Google Drive folder lets **all Google accounts in your Family group** (Gemini Web, Gemini in Google Docs, Claude/ChatGPT Projects) and the optional local CLI agent (`agy-gdrive`) collaborate on long-horizon (`> 5h`) projects with zero mandatory local setup.

---

## 1. One-Time Setup in Gemini Web (Create Your `gdrive-mode` Skill)

1. Open `01_prompts/templates/WEB_SKILLS_SPEC.md` (or `.txt` mirror).
2. In Gemini Web, create a **Gemini Skill** named `gdrive-mode` using the specification in `WEB_SKILLS_SPEC.md` and attach `00_RULES.txt` and `00_INDEX.txt` from Google Drive (live-synced).
3. Share the Skill with View/Edit access across your Family accounts (they inherit the shared `gemini-workspace` Drive folder).
4. From then on, just state what you want in plain language (start a project, hand off to another account, run a playbook, enable Mastery Mode, or run a clean-room audit) and `gdrive-mode` routes to the right child workflow automatically.

---

## 2. Editing Project `.md` Files Directly in Google Drive (No Local CLI Needed)

- All canonical project files (`CONTEXT.md`, `TASKS.md`, `states/<acc>.md`, `docs/*.md`, `outputs/*.md`) are native **`.md`**.
- **In-place edit**: Double-click any `.md` file in Google Drive to open it in **Google Docs Markdown Mode** (preserves the `.md` extension, same Drive File ID, real-time co-editing, and version history) and use **Gemini in Google Docs** to edit it directly.
- **Critical rule**: Never create Google Docs **Document Tabs** inside handoff files; Gemini truncates sub-tabs.
- **Voyager exports**: Drop Markdown chat exports into `02_inbox/` or `03_projects/<slug>/logs/` as `YYYY-MM-DD_HHMM_<account>_<topic>.md`.

---

## 3. Running a Long-Horizon Project Across Accounts

### Starting a Project
1. Pick a Playbook from `01_prompts/playbooks/` (`deep-research-wiki`, `longform-canvas`, `multimodal-corpus`, `socratic-tutoring`, `architecture-redteam`).
2. Create `03_projects/<slug>/` with `CONTEXT.md`, `TASKS.md`, `src/`, `docs/`, `refs/`, `logs/`, `outputs/`, and `states/<your-account>.md` (or run `gdrive-lib project init <slug> --playbook <id> --account <acc>` locally).

### Switching Google Accounts Mid-Task (Sufficient Handoff + Read-Verify-Act)
1. **Account A (Leaving)**:
   - Update `CONTEXT.md` (bump `handoff_id` and `updated_at`, record settled decisions, dead ends, `Required Reading Manifest <= 6` shared files, and exact next action).
   - Update `TASKS.md` and `states/<accA>.md`.
   - If `src/` changed, update the affected files in `docs/`.
2. **Account B (Joining)**:
   - Open `Shared with me -> gemini-workspace -> 03_projects/<slug>/`.
   - Create `states/<accB>.md` from `01_prompts/templates/ACCOUNT_STATE_TEMPLATE.md` (isolates Account B's role and prevents self-review bias).
   - Read `CONTEXT.md`, `TASKS.md`, and the `Required Reading Manifest`.
   - Output the **Turn-1 Relay Comprehension Check** (echo `handoff_id`/`updated_at`, summarize goal/decisions/dead-ends, 1-line takeaway per file) and wait for user approval before writing new work.

---

## 4. Optional Per-Project Mastery Mode (Strictly Additive)

- When you explicitly decide you want to **fully master** a specific project (not the whole workspace), enable Mastery Mode for that project only.
- This creates `03_projects/<slug>/learning/` (`MASTERY.md`, `attempts/`, `audits/`) and appends a `## Learning (Mastery Mode)` section to `CONTEXT.md`.
- Existing `CONTEXT.md` content, `TASKS.md`, `src/`, `docs/`, `refs/`, `logs/`, and `outputs/` are **never overwritten or removed**.

---

## 5. Optional Local Acceleration (`agy-gdrive`)

- Local edits in `~/tools/agy-gdrive/gdrive-lib/` sync automatically via `rclone mount`, and background project sync runs via `gdrive-lib autosync` (`systemd --user` timer).
- Run `gdrive-lib index --write` to refresh `00_INDEX.md` and `00_INDEX.txt`.
- Run `gdrive-lib project status` to inspect all active projects, leases, per-account states, and mastery stages.
- Run `gdrive-lib autosync set-access <NN>_<slug> --path <subdir> --owner local|web|shared|locked` to update directory permissions and publish `docs/SYNC_POLICY.md`.

---

## 6. Getting Help (`gdrive-help`: Local & Web + `how` / `why` / `teach`)

- **In Gemini Web**: Ask in plain language (for example, *"explain how cross-account handoff works"*, *"why is `src/code/` read-only on Web?"*, or *"teach me how `01_dotfiles` syncs between local and Web"*). `gdrive-mode` routes to **Skill 7 (`gdrive-help`)** without mutating project files.
- **In Local `agy-gdrive`**: Run `/gdrive-help` or ask any `how` / `why` / `teach` question in `gdrive-mode` to get Local CLI or Web guidance backed by real repo files and `docs/SYNC_POLICY.md`.
