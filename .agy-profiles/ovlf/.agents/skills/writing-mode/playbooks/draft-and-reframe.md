# Playbook: Draft and Reframe (Story, Abstract, Intro, Experiments, Figures)

Use when drafting a new section from notes/ideas or reframing an existing Abstract/Introduction for top-venue CS taste.

## Steps

1. **Read owner skill:** Read `../../bestpaper-writing/SKILL.md`.
2. **Extract facts without inventing:** Collect the user's real problem, gap + cause, key insight, closest work, method components, and headline numbers. If critical facts are missing, ask once in a compact list or mark `[TODO: ...]`.
3. **Lock terms & claims:** List established technical terms to preserve verbatim and draft a compact claim-evidence map (strongest wording the evidence supports).
4. **Skeleton first:** Build a 1-line-per-paragraph outline (each line = paragraph topic sentence) before prose. Verify no claim is repeated across paragraphs and no undefined jargon appears.
5. **Draft with award-paper rhythm:** Consult `../../bestpaper-writing/scripts/find_exemplars.py` if helpful for pacing (never copy phrases). For Abstracts, follow `../../bestpaper-writing/references/abstract.md` (short single-thesis S1 `<= 18` words, ideal-vs-practice tension in S2, concession + structural critique without narrow examples, perspective-vs-mechanism split across overview and `Specifically,`, consensus domain anchors over vague paraphrases, and no hollow prefixes like `Extensive experiments`). Write crisp, rhythmic top-venue English with zero em-dashes and minimal trailing `-ing` clauses.
6. **If Method is included:** Switch to `method-clarity.md` (`../../research-paper-writing/SKILL.md`) for the Method section so it stays effortlessly readable.
7. **Quick deterministic check:** Run `python3 ../../bestpaper-writing/scripts/check_draft.py <file>` on the drafted Abstract/Intro (when saved to a file) and resolve any `ERROR` and any unjustified Abstract `WARN` (S1 focus, hollow prefixes, S4/S5 overlap) before delivering.
8. **Deliver:** Provide the clean `.tex`/`.md` text plus any `[TODO]` items and claim-evidence notes. Do **not** launch a multi-round reviewer loop unless the user asked for AutoResearch iteration.
