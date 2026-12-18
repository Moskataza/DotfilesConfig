---
project: template
account: local-agent
kind: prompt
updated: 2026-12-18
status: active
---

# Playbook: Multi-Week Socratic Tutoring (`socratic-tutoring`)

> **Best for**: Sustained skill acquisition over weeks with weak-spot tracking, spaced repetition, and optional additive Mastery Mode (`learning/`).

## Directory Mapping (`03_projects/<slug>/`)
- `refs/`: Textbooks, problem sets, syllabi, and reference solutions.
- `docs/`: Curriculum roadmap and concept dependency graph.
- `outputs/`: Concept summaries, worked examples, and personal cheat sheets.
- `learning/` (enable via Mastery Mode): `MASTERY.md` (Stage 1/2/3 ledger + weak-spot schedule), `attempts/` (unassisted exercises), `audits/` (cross-account Stage 3 clean-room exams).
- `states/<account>.md`: Separate `proposer` (tutor) and `auditor` (strict examiner) accounts.

## Operating Loop
1. **Diagnose Baseline**: Map prerequisites and weak spots into `docs/` (and `learning/MASTERY.md` when Mastery Mode is enabled).
2. **Progressive Scaffold Removal**:
   - Stage 1: Worked examples with predict-next pauses.
   - Stage 2: Socratic hints only (no complete answers).
   - Stage 3: Closed-book production in `learning/attempts/` audited by a second Google account in `learning/audits/`.
3. **Spaced Repetition**: Record every miss with a next-review date; open each new session by re-testing due items before introducing new topics.
4. **Handoff**: Update `CONTEXT.md` with mastery progress and the exact next concept/drill.
