---
name: principle-append-before-merge
description: "Eliminate cross-account write collisions by writing independent timestamped files into 02_inbox/ or logs/ first, then merging into CONTEXT.md in a separate curated step."
user-invocable: false
---

# Append Before Merge

- Google Drive allows duplicate filenames in the same folder and multiple Google accounts may produce notes concurrently.
- Never overwrite another account's log or inbox export. Write new drops as unique append-only files (`YYYY-MM-DD_<topic>_<acc>.md`).
- Merge findings into `03_projects/<slug>/CONTEXT.md` only as an explicit, single-writer synthesis step (`gdrive-handoff`).
