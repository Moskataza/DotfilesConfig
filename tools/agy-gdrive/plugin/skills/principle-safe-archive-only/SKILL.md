---
name: principle-safe-archive-only
description: "Prefer non-destructive archival (99_archive/) for routine cleanup; require a dry-run preview plus explicit human confirmation before any permanent delete via gdrive-lib delete --confirm-delete."
user-invocable: false
---

# Safe Archive First, Confirm Before Delete

- Default to `gdrive-lib archive <rel-path>` so obsolete workspace files move to `99_archive/YYYY-MM-DD/<rel-path>` and stay recoverable.
- Never run raw `rm`, `rclone delete`, or `rclone purge` directly.
- When permanent deletion is genuinely needed (in `ai-drive:` or `gdrive:`):
  1. Run `gdrive-lib delete [--scope ...] [--recursive] <path>` without `--confirm-delete` to preview via `--dry-run`.
  2. Show the exact target path(s) to the user and wait for explicit approval.
  3. Only then execute with `--confirm-delete`.
