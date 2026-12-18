# Playbook: Method Clarity (Foolproof Technical Explanation)

Use when drafting, restructuring, or simplifying a Method section (or any dense technical explanation) so a reader understands it on the first pass.

## Steps

1. **Read owner skill:** Read `../../research-paper-writing/SKILL.md` and `../../research-paper-writing/references/method.md`.
2. **Pipeline overview first:** Write a 2–4 sentence bird's-eye summary (`input -> stages -> output`) that mirrors the overview figure and Introduction contributions.
3. **Decompose into modules:** Map one subsection per core module. For each module, enforce the three elements:
   - **Motivation:** concrete bottleneck or failure this module resolves (1–2 sentences).
   - **Forward-pass Design:** plain-English execution order (`Given X, we first ..., then ..., yielding Y`) *before* equations.
   - **Technical Advantage:** why this design beats the naive/prior alternative.
4. **Enforce Term Budget:**
   - Cut unnecessary coined names and single-use acronyms.
   - Define every remaining term and mathematical symbol in plain words at or before its first use.
   - Keep established technical terms fixed (no synonym rotation).
5. **Reverse-outline check:** Read only the first sentence of each paragraph in order. Confirm the logic flows cleanly without hidden context.
6. **Register pass:** Tighten into concise CS top-venue English (no textbook verbosity, no em-dashes, no AI-tone filler, LaTeX macros/refs intact).
7. **Deliver:** Return the clean Method prose, a compact First-Use Term Check (if new symbols/terms were introduced), and any `[TODO]` gaps where mechanism details were not provided.
