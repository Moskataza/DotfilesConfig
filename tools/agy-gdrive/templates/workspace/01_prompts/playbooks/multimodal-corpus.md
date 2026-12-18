---
project: template
account: local-agent
kind: prompt
updated: 2026-12-18
status: active
---

# Playbook: Multimodal Corpus Analysis (`multimodal-corpus`)

> **Best for**: Long lecture videos, podcasts, scanned textbooks, slide decks, and UI/design mocks where Gemini Web's native multimodal context outperforms text-only CLI agents.

## Directory Mapping (`03_projects/<slug>/`)
- `refs/`: Raw audio, video, PDFs, scanned pages, and design screenshots (`refs/MANIFEST.md` required when `> 4` files, listing duration/pages and status).
- `outputs/notes/`: Structured per-source notes with timestamps or page anchors (`01_lecture-notes.md`, ...).
- `outputs/error_bank.md`: Misconceptions, edge cases, and questions extracted from the corpus.
- `docs/`: Cross-source concept map and synthesis index.
- `logs/`: Session extraction logs (`YYYY-MM-DD_HHMM_<acc>_<source>.md`).

## Operating Loop
1. **Inventory First**: List all media files in `refs/MANIFEST.md` with target extraction schema (timestamps, formulas, diagrams, action items).
2. **Batch Extraction**: Process 1-2 media files per session into `outputs/notes/` with explicit `[MM:SS]` or `[p.XX]` anchors so any future account can verify claims without re-watching everything.
3. **Cross-Source Synthesis**: Merge recurring concepts into `docs/` and log unresolved questions in `outputs/error_bank.md`.
4. **Handoff**: Mark completed `refs/` items in `refs/MANIFEST.md` and `TASKS.md`, and name the next unprocessed file in `CONTEXT.md`.
