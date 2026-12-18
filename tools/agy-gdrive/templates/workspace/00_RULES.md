# gemini-workspace — Shared AI Workspace Rules (Constitution)

> **Scope**: Applies to ALL editors and readers of `gemini-workspace` — humans, web AI apps (Gemini Web, Gemini in Google Docs, Claude Projects, ChatGPT Projects), multiple Google accounts in a Family group, and local CLI/Agent tools (`agy-gdrive` / `rclone`).
> **Mirror**: `00_RULES.txt` is an identical plain-text mirror for legacy Drive pickers that filter out `.md` files.

---

## 1. Core Principles (Environment-Agnostic)

1. **Organize by Project/Topic, NEVER by Account**
   - Google accounts are interchangeable compute/quota channels. Never create top-level `acc1/projectA` or `acc2/projectA` folders.
   - Inside a project (`03_projects/<slug>/`), separate **shared project truth** (`CONTEXT.md`, `TASKS.md`, `src/`, `docs/`, `outputs/`, `refs/`) from **per-account state** (`states/<account>.md`).
2. **Pure `.md` First + Native Google Docs Editing (No Document Tabs)**
   - Keep canonical project files in native **`.md`** (Markdown). Double-clicking `.md` in Google Drive opens Google Docs Markdown Mode in-place (same File ID, real-time co-edit, version history, and Gemini in Docs editing).
   - **Never use Google Docs Document Tabs** for project state or handoffs; Gemini truncates or misses sub-tabs.
   - `.txt` mirrors (`00_RULES.txt`, `00_START_HERE.txt`, `00_INDEX.txt`, `WEB_SKILLS_SPEC.txt`, `CONTEXT.handoff.txt`, `SKILL.bundle.txt`) are generated read-only mirrors. Edit the canonical `.md` file, not the `.txt` mirror.
3. **Append Before Merge (Prevent Google Drive Duplicate Collisions)**
   - Google Drive allows two files with the exact same name in the same folder.
   - Never have two accounts edit the same log file concurrently.
   - Drop new session outputs as unique append-only files in `02_inbox/` or `03_projects/<slug>/logs/` using:
     `YYYY-MM-DD_HHMM_<account>_<topic>.md` (or `YYYY-MM-DD_<topic>_<account>.md`).
4. **Shared vs. Per-Account State (Prevent Self-Review Bias)**
   - When a new Google account joins `03_projects/<slug>/`, create `states/<account>.md` from `01_prompts/templates/ACCOUNT_STATE_TEMPLATE.md`.
   - Record each account's role (`proposer`, `reviewer`, `auditor`), Turn-1 Relay Comprehension Receipt, and independent critique in its own `states/<account>.md` so an incoming reviewer does not inherit the proposer's framing or fall into self-review bias.
5. **Sufficient Handoff + Read-Verify-Act Comprehension Gate**
   - **Outgoing Account A** must complete the 5-item Handoff Checklist in `CONTEXT.md`:
     1. Bump `handoff_id` and `updated_at` in `CONTEXT.md` frontmatter.
     2. List exact files changed or created.
     3. Record settled decisions and dead ends so Account B does not repeat failed paths.
     4. Maintain a `Required Reading Manifest` (`<= 6` shared files with section anchors).
     5. State the exact next action and done criteria.
   - **Incoming Account B** must NEVER start editing immediately:
     1. Read shared `CONTEXT.md`, `TASKS.md`, and every file in the `Required Reading Manifest`.
     2. Output a **Turn-1 Relay Comprehension Check** echoing `handoff_id` and `updated_at`, summarizing goal/decisions/dead-ends, and giving a 1-line takeaway per required file.
     3. Wait for explicit user confirmation before writing new project work, then log the receipt in `states/<accB>.md`.
6. **Additive Mastery Mode (Per-Project Opt-In Only)**
   - Mastery Mode (3-stage scaffold removal) is enabled **per project** only when the user explicitly asks to master that project.
   - Enabling Mastery Mode is **strictly additive**: create `03_projects/<slug>/learning/` (`MASTERY.md`, `attempts/`, `audits/`) and append a `## Learning (Mastery Mode)` section to `CONTEXT.md`. NEVER overwrite, delete, or replace existing `CONTEXT.md` content, `TASKS.md`, `src/`, `docs/`, `refs/`, `logs/`, or `outputs/`.
7. **Source & Documentation Discipline (`src/` and `docs/`)**
   - Keep project working/code files in `src/` and project documentation (including docs built with Matt Pocock skills) in `docs/`.
   - Whenever `src/` or settled architecture decisions change, update the corresponding `docs/` files in the same handoff wave and list them in `CONTEXT.md`.
8. **Archive First; Explicit Human Confirmation Before Delete**
   - Default cleanup moves obsolete files to `99_archive/YYYY-MM-DD/<original-relative-path>`.
   - **Hard deletion is forbidden without explicit human approval** naming the exact file path(s).
9. **Native Google Docs Quarantine & Web Attachment Budget**
   - Native `.gdoc`/`.gsheet`/`.gslides` files (e.g. legacy "Export to Docs") belong in `05_gdocs_quarantine/`.
   - Every folder under `04_skills/<skill-name>/` MUST contain `<= 10` files (including `SKILL.bundle.txt`), each `<= 100 MB`.

---

## 2. Standard Directory Contract

| Path | Role | Who Writes | Naming / Format Rule |
| :--- | :--- | :--- | :--- |
| `00_START_HERE.md` / `.txt` | Workspace onboarding guide | Maintained via templates | Read first by any new account/app |
| `00_RULES.md` / `.txt` | This constitution | Maintained via templates | Live-sync or attach to web Skills |
| `00_INDEX.md` / `.txt` | Full workspace file index | Local librarian only (single writer) | Auto-generated; read-only for web apps |
| `01_prompts/templates/` | Shared templates + `WEB_SKILLS_SPEC.md` | Curated edits | Reuse when scaffolding projects/skills |
| `01_prompts/playbooks/` | 5 long-horizon task playbooks | Curated edits | Reference by playbook ID in `CONTEXT.md` |
| `02_inbox/` | Fast drop zone (Voyager exports, dumps) | Any account (append-only) | `YYYY-MM-DD_<topic>_<actor>.<ext>` |
| `03_projects/<NN>_<slug>/` | Active numbered project workspace (e.g. `01_dotfiles/`) | Shared + per-account split | 2-digit prefix + lowercase slug |
| `04_skills/<skill-name>/` | Reusable cross-account Skill bundles | Curated edits | `SKILL.md` + `SKILL.bundle.txt`, `<= 10` files |
| `05_gdocs_quarantine/` | Native `.gdoc`/`.gsheet`/`.gslides` | Web Drive only (skipped by rclone) | Export to `.md`/`.pdf` for CLI reuse |
| `99_archive/` | Recoverable archive (replaces delete) | Move-only | `99_archive/YYYY-MM-DD/<rel-path>` |

### Standard `03_projects/<NN>_<slug>/` Layout

```text
03_projects/<NN>_<slug>/  # e.g. 03_projects/01_dotfiles/, 03_projects/02_paper/
├── CONTEXT.md            # Shared canonical state (flat YAML, decisions, dead-ends, reading manifest, next action)
├── TASKS.md              # Shared phase & atomic task checklist ([x] / [/] / [ ])
├── src/                  # Project's own source / working files
│   ├── code/             # [Local->Drive read-only snapshot] Synced from local production repo
│   └── writing/          # Working drafts / shared writing inputs
├── docs/                 # Project documentation (CODEBASE_FACTS.md + repo/ are Local->Drive read-only)
├── refs/                 # Read-only input sources (>4 files requires refs/MANIFEST.md)
├── logs/                 # Append-only session logs, Voyager exports, retrospectives (*_retro_<acc>.md)
├── outputs/              # Formal deliverables organized by Playbook (Web owns; local auto-pulls read-only)
├── states/               # Per-account state (<account>.md) to isolate roles & prevent self-review bias
│   └── <account>.md
└── learning/             # [OPT-IN ADDITIVE ONLY] Created only when Mastery Mode is enabled for this project
    ├── MASTERY.md
    ├── attempts/
    └── audits/
```

### Sync Ownership Boundaries (`sync` / `copy` / `bisync`)
- **Local owns (Web read-only)**: `docs/CODEBASE_FACTS.md`, `docs/repo/`, `src/code/` — auto-synced one-way from local production repos (`sync-repo`). Web Gemini must never edit these files.
- **Web owns (Local read-only pull)**: `outputs/`, `logs/`, `states/` — Web Gemini writes here; local `autosync` pulls via `copy-pull` without overwriting Web.
- **Shared two-way (opt-in `bisync`)**: Only explicitly registered shared folders (e.g. `src/writing/`) use `rclone bisync` with `--conflict-resolve newer --conflict-loser num`.

---

## 3. Required Flat YAML Frontmatter

Every `.md` file added to `02_inbox/` or `03_projects/<slug>/` MUST use **100% flat top-level YAML** (no nested maps or multi-line YAML objects) so `00_INDEX.md` and all web AI models parse it cleanly:

```yaml
---
project: <project-slug>
account: <acc1 | acc2 | claude-web | chatgpt-web | local-agent>
kind: <handoff | tasks | account-state | mastery | research | export | note | prompt | decision>
source_url: <optional chat or reference url>
updated: YYYY-MM-DD
status: <inbox | active | paused | completed | archived>
---
```
