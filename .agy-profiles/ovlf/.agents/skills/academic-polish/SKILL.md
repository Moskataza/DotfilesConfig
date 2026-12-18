---
name: academic-polish
description: Faithfully polish existing academic prose, rewrite Chinese drafts into top-venue CS English, and perform scoped paragraph or section edits while keeping clear author wording and established technical terms. Use when polishing a draft, removing AI tone, calibrating claims without changing scientific meaning, or checking term first-use consistency.
---

# Academic Polish

Distilled from `WenyuChiou/academic-writing-skills` (author-wording preservation, Class A-D change control, guest-term first-use discipline) and `HKUSTDial/Supervisor-Skills` `paper-polish` (conservative edits, CN-to-EN rewriting, AI-tone removal).

## Non-Negotiable Contract

1. **Keep clear author wording and established technical terms.** Preserve the author's research goal, comparisons, inference scope, and established terminology. Never rename standard domain terms or rotate synonyms across sentences.
2. **Never silently alter scientific meaning.** Pure language fixes (grammar, word order, conciseness, idiomatic top-venue phrasing) proceed directly. Any edit that changes claim strength, causality, scope, or qualifiers must be flagged explicitly for confirmation.
3. **Never fabricate content.** Add no numbers, thresholds, citations, equations, baselines, or mechanisms that are absent from the source. Mark genuine gaps with `[TODO: ...]`.
4. **Minimal and early-defined terminology.** Introduce new terms or acronyms only when reused repeatedly. Define any non-standard term in plain words on its first occurrence.
5. **LaTeX-safe editing.** Preserve `\cite{}`, `\ref{}`, `\label{}`, equations, and custom macros verbatim unless fixing a syntax bug. Use non-breaking ties (`ResNet~\cite{...}`, `Fig.~\ref{...}`).

## Scope and Change Classification

Classify every requested edit before touching text (details in `references/term-and-meaning-lock.md`):

- **Class D (Surface / default for polish):** grammar, flow, conciseness, AI-tone removal, CN-to-EN rewriting without changing claims. Edit directly; keep scope bounded to the requested passage.
- **Class B (Evidence / method):** numbers, equations, experimental claims, or mechanism descriptions. Verify against the source draft; never drop verified numbers or qualifiers.
- **Class A (Semantic contract):** thesis, gap, contribution, or causal framing. Stop and route to `../bestpaper-writing/SKILL.md` or ask before changing.

## Workflow

1. **Understand role first.** Identify which section the passage belongs to (Abstract, Intro, Method, Experiments, Related Work, Conclusion) and consult `references/section-conventions.md` only when needed.
2. **Check if structural.** If the passage has broken logic or lacks a coherent story, tell the user it needs redrafting (`../bestpaper-writing/SKILL.md` for story/taste or `../research-paper-writing/SKILL.md` for Method clarity) rather than polishing broken prose.
3. **Apply light-touch top-venue polish.**
   - Default to the smallest edit that achieves crisp, readable CS top-venue English.
   - Remove AI-tone tells (`references/ai-tone-guardrails.md`): grandiose framing, trailing participial `-ing` clauses (`..., enabling ...`), marketing adjectives, and em-dashes used as sentence connectors.
   - Match verb strength to evidence (`references/academic-phrasebank.md`).
   - For Chinese drafts: extract the core proposition first, restore implicit causal/contrastive links, convert stacked nominalizations back to verbs, and keep established English technical terms fixed.
4. **Verify meaning and terms.** Compare sentence by sentence against the original. Flag every edit that touches claim strength or scope, audit high-ambiguity domain terms against reviewer reflex (e.g., `transferability` vs. `attack effectiveness`), preserve crisp consensus domain anchors over verbose paraphrases, cut hollow prefixes (`Extensive experiments` → `Experiments`), and list any undefined guest terms introduced before their definition.

## Output Contract

Return:
1. **Polished text** (drop-in Markdown or LaTeX matching the input format).
2. **Change notes** (compact list): only list non-trivial edits, explicitly separating `Pure language` from `Meaning/scope check needed`.
3. **Term check** (only if issues exist): undefined terms on first use, inconsistent terminology, or unnecessary jargon to cut.

## References

Load only what the current passage needs:
- `references/term-and-meaning-lock.md`: Class A-D rules, author-wording lock, guest-term first-use table, LaTeX protected contexts.
- `references/ai-tone-guardrails.md`: banned AI patterns and natural-prose remedies.
- `references/academic-phrasebank.md`: calibrated verb ladder and top-venue phrasing.
- `references/section-conventions.md`: tense, voice, and register by section.
