---
project: template
account: local-agent
kind: prompt
updated: 2026-12-18
status: active
---

# Playbook: Longform Writing & RFCs (`longform-canvas`)

> **Best for**: Papers, technical books, architecture RFCs, and multi-chapter drafts edited over days with Gemini Canvas and Google Docs Markdown Mode.

## Directory Mapping (`03_projects/<slug>/`)
- `CONTEXT.md`: Locks thesis, target audience, tone, and canonical terminology glossary so cross-account prose never drifts.
- `docs/`: Master outline (`OUTLINE.md`), style sheet (`STYLE.md`), and terminology glossary.
- `outputs/chapters/`: One `.md` file per chapter/section (`01_intro.md`, `02_design.md`, ...).
- `src/`: Diagrams, code snippets, or benchmark scripts referenced by chapters.
- `refs/`: Citations, data tables, and prior drafts.
- `states/<account>.md`: Separate `proposer` (drafting) and `reviewer` (line-editing / logic critique) accounts.

## Operating Loop
1. **Lock Spine First**: Finalize `docs/OUTLINE.md` and canonical terms in `CONTEXT.md` before drafting Chapter 1.
2. **Chapter-Level Refinement**: Draft and revise one chapter at a time in Canvas or Google Docs Markdown Mode; keep `TASKS.md` updated per chapter (`outline -> draft -> critique -> final`).
3. **Sync `docs/` & `src/`**: Whenever a chapter changes an API, diagram, or definition, update `src/` and `docs/` in the same handoff.
4. **Cross-Account Cold Read**: Hand finished chapters to a fresh account (`states/<accB>.md`) to check argument flow, jargon consistency, and unsupported claims.
