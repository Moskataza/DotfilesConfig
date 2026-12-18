---
project: template
account: local-agent
kind: prompt
updated: 2026-12-18
status: active
---

# Playbook: Deep Research Wiki (`deep-research-wiki`)

> **Best for**: Multi-day literature reviews, competitive analysis, technical surveys, and living domain knowledge bases (Karpathy `raw/` + `wiki/` compilation pattern).

## Directory Mapping (`03_projects/<slug>/`)
- `refs/`: Immutable raw sources (papers, PDFs, Deep Research exports, Voyager exports). Add `refs/MANIFEST.md` once `> 4` files.
- `outputs/wiki/`: Compiled evergreen Markdown articles (`index.md`, topic pages, `EVIDENCE_MATRIX.md`) with inline citations back to `refs/` or `logs/`.
- `docs/`: High-level synthesis, taxonomy rules, and glossary.
- `logs/`: Chronological Deep Research session notes (`YYYY-MM-DD_HHMM_<acc>_<topic>.md`).
- `states/<account>.md`: Per-account research log, comprehension receipts, and cross-account fact-check critiques.

## Operating Loop
1. **Collect (Raw Only)**: Run Gemini Deep Research on one narrow sub-question per session. Export raw findings to `refs/` or `logs/` without editing prior raw files.
2. **Compile (`outputs/wiki/`)**: Distill raw findings into atomic wiki pages and update `outputs/wiki/EVIDENCE_MATRIX.md` (Claim | Source | Confidence | Contradictions).
3. **Cross-Account Fact Check**: Periodically switch to a second Google account (`role: reviewer` in `states/<accB>.md`) to verify citations and hunt for confirmation bias.
4. **Handoff**: Record covered sub-questions, dead-end search queries, and the next sub-question in `CONTEXT.md`.
