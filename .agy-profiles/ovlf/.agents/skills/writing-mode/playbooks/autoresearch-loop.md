# Playbook: AutoResearch Self-Check Loop (Opt-In)

**Trigger:** Run ONLY when the user explicitly asks to keep self-checking / iterating until the draft reaches a target quality goal (e.g., "不断自查闭环直到达标", "AutoResearch 迭代修改", "review and fix until ready").

## Goal Definition

Before Round 1, state the concrete stop condition (default if user gives none):
- `0 CRITICAL` findings from `paper-reviewer`
- `0 ERROR`s from `check_draft.py` (for Abstract/Intro/full paper)
- `<= 2 MAJOR` findings (with zero unresolved term/clarity/attribution MAJORs)
- Maximum **3 iterations** (prevent infinite churning; stop early if `PASS` or `BLOCKED`).

## Loop Procedure

For each round `r = 1 .. max_rounds`:

1. **Deterministic Lint:** Run `python3 ../../bestpaper-writing/scripts/check_draft.py <target_file>` (and `check_figures.py` if figures are present). Record exact `ERROR` and `WARN` lines.
2. **Independent Adversarial Review:** Read `../../paper-reviewer/SKILL.md` and run a strict 5-dimension + AI-tone review on the current draft. Produce the **Gate Verdict** (`PASS` / `NEEDS_REVISION` / `BLOCKED`) with quoted evidence.
3. **Evaluate Stop Condition:**
   - If `PASS` → exit loop and deliver final artifact + convergence summary.
   - If `BLOCKED` (only missing real experiments, ablations, citations, or mechanisms remain) → fix any non-blocked prose/clarity issues first, then exit loop and list the exact `[TODO]` blockers for the author.
   - If `NEEDS_REVISION` → proceed to Step 4.
4. **Route Targeted Fixes (Never Blind Rewrite):**
   - Story / framing / claim-calibration / Abstract-Intro issues → apply `../../bestpaper-writing/SKILL.md`.
   - Method clarity / missing forward-pass intuition / paragraph flow → apply `../../research-paper-writing/SKILL.md`.
   - Grammar / AI-tone / term consistency / LaTeX ties / wording preservation → apply `../../academic-polish/SKILL.md`.
   - Preserve verified numbers, citations, and clear author wording across every round.
5. **Log Round Delta:** Record 1 compact line per round: `Round r | CRITICAL/MAJOR/ERROR before -> after | Key fixes`.

## Final Delivery

Return:
1. The final converged `.tex`/`.md` draft.
2. A compact **Convergence Table** (Round 1..N metrics + final Gate Verdict).
3. Any remaining `BLOCKED` / `[TODO]` items requiring author data or decisions.
