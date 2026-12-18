---
project: <project-slug>
account: <initial-account>
kind: mastery
mastery_stage: 1
updated: YYYY-MM-DD
status: active
---

# Mastery Mode: <Project Title>

> **Additive Guarantee**: This `learning/` folder is strictly additive. Enabling or updating Mastery Mode NEVER overwrites or deletes existing files in `CONTEXT.md`, `TASKS.md`, `src/`, `docs/`, `refs/`, `logs/`, or `outputs/`.

## Current Stage
- **Stage**: `1` (1 = Worked Examples + Predict-Next | 2 = Socratic Hints Only | 3 = Closed-Book Output + Clean-Room Audit | `graduated`)
- **Emergency Override**: User may type `OVERRIDE: DROP_TO_STAGE_1` for one full explanation or `MASTERY: OFF` to pause scaffold constraints.

## Three-Stage Scaffold Removal Contract
1. **Stage 1 (Worked Examples + Predict-Next)**:
   - AI demonstrates worked examples step by step, pausing before each critical step so the user predicts the next move before seeing the answer.
2. **Stage 2 (Restricted Hints / Socratic Mode)**:
   - **Hard Rule**: AI MUST NOT give complete solutions or full rewrites.
   - AI may only provide counterexamples, point to the exact line where reasoning broke, or split a stuck problem into smaller sub-questions.
   - User writes independent attempts in `learning/attempts/YYYY-MM-DD_<topic>.md`.
3. **Stage 3 (Closed-Book Output + Cross-Account Clean-Room Audit)**:
   - User closes AI and produces a fresh variant from scratch in `learning/attempts/YYYY-MM-DD_<topic>_closed-book.md`.
   - A **different Google account** (`auditor` role in `states/<auditor>.md`) audits the attempt using **only 4 files**:
     1. `CONTEXT.md` (Goal & Scope)
     2. `learning/MASTERY.md` (Competency Rubric)
     3. The user's closed-book artifact in `learning/attempts/`
     4. Relevant primary spec/reference in `refs/` or `docs/`
   - Auditor writes findings and oral-defense follow-up questions to `learning/audits/YYYY-MM-DD_<topic>_audit_<auditor>.md`.

## Competency Ledger

| Skill / Concept | Target Proof | Current Stage | Verified Closed-Book? | Audit File |
| :--- | :--- | :--- | :--- | :--- |
| <Concept 1> | <Concrete variant to produce unassisted> | 1 | no | - |

## Weak-Spot & Error Log
- <YYYY-MM-DD> — <Recurring mistake or blind spot> (next spaced-repetition check: YYYY-MM-DD)
