# agy-gdrive

Isolated Antigravity (`agy`) assistant plugin and `rclone` boundary CLI for managing a shared cross-account Google Drive workspace (`gdrive:gemini-workspace`, mounted at `~/tools/agy-gdrive/gdrive-lib`) and running safe `rclone` operations across `gdrive:`.

## Isolation Guarantee
- Installs strictly into `~/.agy-profiles/gdrive/.agents/plugins/agy-gdrive/`.
- Exposes `agy-gdrive` and `agy-gdrive-shim` in `~/.zshrc` (same pattern as `agy-matt` / `agy-matt-shim`).
- Never modifies `~/.agy-profiles/matt` or `~/.gemini/config/`.

## Quick Start

```bash
# 1. Install isolated profile + CLI symlink + zsh shims
~/tools/agy-gdrive/bin/install.sh
source ~/.zshrc

# 2. Initialize ai-drive: -> gdrive:gemini-workspace, dirs, and self-describing 00_RULES/templates
gdrive-lib init

# 3. Mount workspace via WSL2/Linux FUSE (near-real-time two-way sync, ~30s poll)
gdrive-lib mount

# 4. Verify health (alias, mount, Drive duplicates, 04_skills <= 10 files)
gdrive-lib doctor

# 5. Launch isolated Antigravity profile
agy-gdrive
# or with shim:
agy-gdrive-shim
```

## Safe Full-Drive & Confirmed-Delete Commands

```bash
# Read/copy/link/size anywhere in full gdrive:
gdrive-lib rc --scope gdrive lsf
gdrive-lib rc --scope gdrive tree "SomeFolder"
gdrive-lib rc --scope gdrive link "gemini-workspace/00_RULES.txt"

# Audit or fix duplicate Drive filenames
gdrive-lib dedupe
gdrive-lib dedupe --apply

# Delete requires dry-run preview + explicit human approval + --confirm-delete
gdrive-lib delete --scope gdrive "path/to/old-file.txt"                  # dry-run only (exit 2)
gdrive-lib delete --scope gdrive "path/to/old-file.txt" --confirm-delete # executes after confirmation

# Refresh shared workspace rules/templates for web AI apps
gdrive-lib seed-rules --force
```

## Workspace Layout (`gemini-workspace`)

```text
gemini-workspace/
├── 00_START_HERE.md / .txt      # Onboarding guide for all web AI apps & shared accounts
├── 00_RULES.md / .txt           # Shared workspace constitution (attach to any web Project)
├── 00_INDEX.md                  # Auto-generated single-writer index
├── 01_prompts/
│   └── templates/               # WEB_APP_SYSTEM_PROMPT.txt, PROJECT_CONTEXT_TEMPLATE.md, LOG_ENTRY_TEMPLATE.md
├── 02_inbox/                    # Multi-account drop zone (Voyager exports, raw notes)
├── 03_projects/<slug>/
│   ├── CONTEXT.md               # Canonical project summary
│   ├── CONTEXT.handoff.txt      # Auto-generated mirror for Gemini Web "Add from Drive"
│   ├── refs/                    # Input assets (PDF, images, CSV, zips)
│   └── logs/                    # Append-only YYYY-MM-DD_<topic>_<acc>.md
├── 04_skills/<skill-name>/      # Reusable cross-account Skill bundles (<=10 files, <=100MB)
├── 05_gdocs_quarantine/         # Drive-only native Google Docs (skipped by rclone)
└── 99_archive/                  # Recoverable archive (default cleanup)
```
