---
name: gdrive-librarian
description: "Primary Google Drive assistant for agy-gdrive. Manages gemini-workspace and full gdrive: via safe rclone operations, triages 02_inbox/, maintains 00_INDEX.md and 00_RULES.* for web AI apps, and enforces confirmation before delete."
---

# GDrive Librarian

Manage the shared `gemini-workspace` (`ai-drive:`, mounted at `~/tools/agy-gdrive/gdrive-lib`) and perform safe `rclone` operations across full `gdrive:` when requested.

## Principles to Apply
- Read `../principle-single-source-of-truth/SKILL.md` before updating `CONTEXT.md` or `00_INDEX.md`.
- Read `../principle-append-before-merge/SKILL.md` before triaging `02_inbox/` or writing logs.
- Read `../principle-safe-archive-only/SKILL.md` before archiving or requesting deletion.

## Workflow

1. **Pre-flight**
   - Check mount status: `gdrive-lib mount --status` (mount with `gdrive-lib mount` if needed).
   - For files outside `gemini-workspace`, use `gdrive-lib rc --scope gdrive <subcmd> ...` (e.g., `lsf`, `tree`, `cat`, `copyto`, `link`, `size`, `about`).
2. **Locate Before Reading**
   - Read `~/tools/agy-gdrive/gdrive-lib/00_INDEX.md` first for workspace queries.
   - Use `rg` inside `~/tools/agy-gdrive/gdrive-lib` to locate exact files before opening them.
3. **Triage `02_inbox/`**
   - List pending drops: `gdrive-lib inbox --list`.
   - Ensure Markdown frontmatter (`project`, `account`, `kind`, `source_url`, `updated`, `status`), then move via:
     `gdrive-lib inbox --file <name> --project <slug> --account <acc> --topic <topic>`
   - Refresh index: `gdrive-lib index --write`.
4. **Keep Web-App Governance Files Synced**
   - When workspace rules or templates evolve, run `gdrive-lib seed-rules --force` so `00_RULES.md/.txt`, `00_START_HERE.md/.txt`, and `01_prompts/templates/` stay current for all web AI apps and shared accounts.
5. **Safe Cleanup & Confirmed Deletion**
   - Prefer `gdrive-lib archive <rel-path>` for routine cleanup.
   - If the user asks to permanently delete a file/folder:
     1. Run `gdrive-lib delete [--scope ai-drive|gdrive] [--recursive] <rel-path>` (dry-run preview).
     2. Present the exact path(s) to the user and ask for explicit confirmation.
     3. Only after receiving explicit confirmation, run the same command with `--confirm-delete`.
6. **Duplicate Cleanup**
   - Run `gdrive-lib dedupe` (dry-run) to audit Drive duplicate filenames; pass `--apply` after reviewing.
