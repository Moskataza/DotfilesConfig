---
name: research-paper-writing
description: Make academic paper sections—especially the Method section—effortlessly clear and logically flowing via pipeline decomposition, three-element module writing (motivation, forward-pass design, technical advantage), reverse outlining, and minimal early-defined terminology. Use when drafting or clarifying Method, diagnosing paragraph flow, or structuring Experiments/Related Work.
---

# Research Paper Writing (Method Clarity & Paragraph Flow)

Owner of **foolproof technical explanation** and **paragraph-level logical flow** inside the `ovlf` writing suite.

- For high-taste top-venue Title/Abstract/Introduction story framing and award-paper prose, use `../bestpaper-writing/SKILL.md`.
- For conservative paragraph polishing and author-wording preservation, use `../academic-polish/SKILL.md`.
- For full 5-dimension pre-submission auditing and AutoResearch gating, use `../paper-reviewer/SKILL.md`.

## Core Principles

1. **Foolproof Method First (Intuition → Steps → Formalism).** A reader should understand what a module takes as input, what it does step by step, and what it outputs *before* decoding equations.
2. **Three Elements per Module.** Every Method subsection covers: (a) **Motivation** (concrete problem it solves), (b) **Module Design** (data/network structure + strict forward order `input -> step 1 -> step 2 -> output`), and (c) **Technical Advantage** (why it beats the obvious alternative).
3. **Minimal & Early-Defined Terms (Keep Domain Anchors).** Minimize coined terms and single-use acronyms. Define every new concept or symbol in plain words at or before its first use, keep established technical terms fixed throughout, and prefer crisp consensus domain anchors (e.g., `CLS- and Patch-token`) over verbose generic paraphrases.
4. **One Paragraph, One Message.** State the paragraph's core claim in its first sentence. Connect consecutive sentences explicitly (cause, contrast, consequence, refinement, or example).
5. **Concise Top-Venue Register.** Be effortlessly clear without sounding like a verbose textbook. Cut filler, avoid incremental-patch framing, and never fabricate details (mark missing equations/mechanisms with `[TODO: ...]`).

## Foolproof Method Workflow (`references/method.md`)

1. **Pipeline Overview first:** Summarize the whole system in 2–4 sentences (overall input → key stages → final output) aligned with the overview figure.
2. **Map modules to subsections:** One subsection per core module, matching figure labels and Introduction contributions.
3. **Draft each module in execution order:**
   - State the concrete failure or bottleneck this module solves (1–2 sentences).
   - Explain the mechanism in plain execution order (`Given [input], we first ..., then ..., producing [output]`).
   - Introduce equations/symbols only after their plain-English role is clear; define every symbol immediately upon first appearance.
   - Close with the concrete technical advantage over alternatives.
4. **Term Audit:** Check that no undefined symbol, acronym, or coined name appears before its explanation.

## Paragraph Flow & Reverse Outlining (`references/does-my-writing-flow-source.md`)

Run this whenever a section feels dense, jumpy, or hard to follow:
1. Extract the section thesis and every paragraph's first sentence (topic sentence).
2. Verify each topic sentence advances the thesis and each body sentence supports its topic sentence.
3. Verify every key noun is self-contained (readable without hidden context).
4. Split, merge, or delete any paragraph that cannot map cleanly to the outline.

## Section References (Load On Demand)

Load only the specific guide needed for the current section:
- Method (primary): `references/method.md`
- Paragraph flow source: `references/does-my-writing-flow-source.md`
- Experiments: `references/experiments.md`
- Related Work: `references/related-work.md`
- Introduction / Abstract / Conclusion (structure reference): `references/introduction.md`, `references/abstract.md`, `references/conclusion.md`
- Example bank: `references/examples/index.md`

## Output Contract

When drafting or clarifying a section, return:
1. A compact **section/module outline** (3–7 bullets).
2. The **revised prose** (Markdown or LaTeX matching the input, preserving `\cite{}`/`\ref{}`/macros).
3. A **First-Use Term Check** (only if new terms/symbols were introduced) and any `[TODO: ...]` gaps that need author input.
