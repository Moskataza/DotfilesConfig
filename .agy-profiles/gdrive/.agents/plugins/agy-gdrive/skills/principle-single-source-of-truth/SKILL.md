---
name: principle-single-source-of-truth
description: "Keep Google Drive (ai-drive:) as the single source of truth; maintain 00_INDEX.md and each project's CONTEXT.md through one writer, and generate .txt mirrors rather than editing duplicates."
user-invocable: false
---

# Single Source of Truth

- `ai-drive:` (`gdrive:gemini-workspace`, mounted at `~/tools/agy-gdrive/gdrive-lib`) is the only canonical store for cross-account knowledge.
- `00_INDEX.md` and `03_projects/<slug>/CONTEXT.md` are single-writer files: update them only through `gdrive-lib index --write` and curated handoff merges, never by letting multiple accounts edit them concurrently.
- Generated mirrors (`CONTEXT.handoff.txt`, `SKILL.bundle.txt`) are read-only outputs of `gdrive-lib pack`. Always edit the canonical `.md` file and re-run `pack`.
