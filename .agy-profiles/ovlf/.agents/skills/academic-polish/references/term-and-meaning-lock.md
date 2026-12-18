# Term and Meaning Lock

Distilled from `WenyuChiou/academic-writing-skills` for bounded, evidence-locked academic polishing.

## 1. Keep Clear Author Wording and Established Terms

- If an author's sentence is already clear, grammatical, and accurate, leave it alone. Do not rewrite for the sake of sounding "fancier".
- Keep established field terms fixed across the entire paper (one concept = one term). Never rotate synonyms (e.g., do not alternate between "module", "block", "engine", and "unit" for the same component).
- Preserve author-chosen method names, dataset names, metric names, and notation verbatim.

## 2. Minimal and Early-Defined Terminology (Term Budget)

- **Zero surprise jargon:** Every non-standard term, coined handle, or acronym must be defined in plain English the first time it appears (ideally in the same sentence or the sentence immediately preceding it).
- **Cut single-use acronyms:** If a phrase is used fewer than 3 times in a section, spell it out instead of introducing an acronym.
- **Prefer plain mechanisms over coined names:** Only coin a name for the core contribution or a major pipeline module; describe auxiliary operations with plain verbs.
- **Keep consensus domain anchors over vague paraphrases:** Do not replace crisp, reviewer-familiar architecture entities (e.g., `CLS- and Patch-token`) with long generic paraphrases (`global semantics and weighted local tokens`). Hide only low-level third-party algorithm names or formulas in the Abstract.
- **Audit high-ambiguity domain terms:** Before finalizing, test each headline term against a reviewer's default domain reflex (e.g., in adversarial attacks, `transferability` defaults to cross-model transfer; use `attack effectiveness across diverse and unknown compressors` if the claim is cross-compressor). Flag mismatches as a Class A/B meaning check.
- **Cut hollow modifiers:** Remove empty prefixes (`Extensive experiments` → `Experiments`, `Remarkable`) and cap `novel` to at most once in the Abstract (reserved for the core perspective).
- When revising a concept-heavy passage, build a quick mental (or reported) **First-Use Term Check**:
  `Term | First-use location | Defined in plain words? | Needed or cuttable?`

## 3. Material Change Classification (Class A-D)

| Class | Touches | Allowed during `academic-polish`? |
|---|---|---|
| **Class A (Semantic)** | Research gap, core claim, contribution, causal vs. correlational framing | **No** without explicit confirmation; flag or route to `bestpaper-writing`. |
| **Class B (Evidence/Method)** | Numbers, datasets, baselines, equations, mechanism steps | **Preserve verbatim**; never alter or drop verified numbers/qualifiers. |
| **Class C (Metadata)** | Authors, citations, bibliography keys, labels | **Preserve verbatim**; never invent or alter citation keys. |
| **Class D (Surface)** | Grammar, articles, tense, conciseness, sentence flow, AI-tone removal | **Yes**; apply directly while preserving meaning. |

## 4. LaTeX Protected Contexts

Before applying any replacement across `.tex` files, treat these spans as protected:
- Math environments (`$...$`, `\[...\]`, `equation`, `align`)
- Reference and citation commands (`\cite{}`, `\citep{}`, `\citet{}`, `\ref{}`, `\eqref{}`, `\label{}`)
- Custom macros (`\ours`, `\eg`, `\ie`, `\etal`, etc.)
- Formatting rules: always keep a non-breaking tie `~` before `\cite{}` and `\ref{}` (e.g., `Table~\ref{tab:main}`, `ResNet~\cite{he2016deep}`).
