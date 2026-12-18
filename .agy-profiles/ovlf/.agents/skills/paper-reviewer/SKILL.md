---
name: paper-reviewer
description: Run a rigorous top-venue CS pre-submission review across five dimensions (macro logic, writing clarity, English grammar, LaTeX format, figure quality) plus banned AI-tone and em-dash scans, with CRITICAL/MAJOR/MINOR severity tags and an AutoResearch pass/fail gate. Adapted from HKUSTDial/Supervisor-Skills pre-submission-reviewer.
---

# Paper Reviewer

Adapted from `HKUSTDial/Supervisor-Skills` (`pre-submission-reviewer`) for CS/ML/CV/NLP/Systems top-venue submissions and AutoResearch self-check loops.

This skill produces a prioritized, evidence-grounded review with severity tags (`CRITICAL` / `MAJOR` / `MINOR`) and concrete fix suggestions. It does **not** rewrite the paper directly; in an AutoResearch loop, `writing-mode` consumes its verdict and routes fixes to the owning writing skill.

## Step 0: Scope and Deterministic Pre-Check

1. **Default paradigm:** STEM / CS technical paper (weight Introduction narrative chain, contribution-to-section mapping, Method foolproof clarity, baseline/ablation attribution, LaTeX hygiene, and figure readability). If the manuscript is theory or benchmark-focused, adapt expectations accordingly (proofs for theory; coverage/contamination for benchmarks).
2. **Deterministic lint (when reviewing Abstract/Intro or full `.tex`/`.md`):** If Python is available, run `../bestpaper-writing/scripts/check_draft.py <file>` (and `check_figures.py` if figures exist) to catch em-dashes, trailing participial clauses, connector density, and AI-draft habits objectively before semantic review.

## Five-Dimension Review Procedure

Load reference files on demand from `references/`:

### Dimension 1: Macro Logic (`references/logic-and-structure.md`)
- Introduction chain intact: motivation with credit to prior work → concrete gap & cause → direct insight → method overview → evidenced results & contributions.
- Contributions map one-to-one to Method subsections and Experiments/Ablations.
- Headline results are properly attributed (ablations isolate the core mechanism from peripheral factors). Missing attribution is `MAJOR`.
- Claims match evidence: flag unscoped "first", "solves", or "state-of-the-art" without benchmark/condition bounds.
- Every broken link in the core argument chain is `CRITICAL`.
- **Abstract framing precision (when Abstract is reviewed):** S1 stays short (`<= 18` words) with a single thesis (no `, which` bundling); S2 establishes ideal-vs-practice tension; prior-work critique stays structural via concession without narrow examples; contribution overview states the high-level perspective while `Specifically,` gives the concrete mechanism without repeating core phrases. Flag structural overlap or broken tension as `MAJOR`.
- **Retrieval-grounded check (when web/literature search is available and full paper is reviewed):** check for missed canonical baselines or closely related recent work; flag genuine omissions as `MAJOR`. If unavailable, state skipped.

### Dimension 2: Writing Details and Reader Clarity (`references/logic-and-structure.md`)
- **One message per paragraph** with an explicit topic sentence first.
- **Method foolproof check:** can a reader understand what each module takes in, does step-by-step, and outputs before decoding heavy equations? Missing mechanism details or vague abstract nouns ("state", "module processes information") are `MAJOR`.
- **Term budget, precision & domain anchors:** flag any non-standard term, symbol, or acronym used before being defined in plain words, inconsistent naming of the same concept, high-ambiguity domain terms that misstate the contribution boundary (e.g., `transferability` when claiming cross-compressor `effectiveness`), or verbose generic paraphrases where a standard domain anchor (e.g., `CLS- and Patch-token`) is clearer (`MAJOR` if recurring or claim-distorting).
- **Hollow modifiers:** flag empty prefixes (`Extensive experiments`, `Remarkable`) or repeated `novel` (`> 1` in Abstract) as `MINOR` (or `MAJOR` when combined with other AI-tone tells).
- Smooth sentence-to-sentence transitions; no orphan paragraphs; split overly dense paragraphs (>10 lines in two-column LaTeX).
- No redundant repetition across Abstract, Intro, and Contributions.

### Dimension 3: English Grammar (`references/grammar-rules.md`)
- Cite specific rule IDs from `references/grammar-rules.md`: articles (`a`/`an`/`the`), subject-verb agreement, tense consistency (Related Work past, Method present, Results past/present consistently), passive overuse, `which` vs. `that`, sentence length, and Chinglish residues.

### Dimension 4: LaTeX Format (`references/latex-rules.md`)
- Contiguous equation numbering; every numbered equation referenced.
- Non-breaking ties before citations and refs (`ResNet~\cite{...}`, `Fig.~\ref{...}`).
- Clean labels (underscores, no spaces), vector figures (PDF/SVG/TikZ, no raster plots), booktabs tables, page-limit compliance.

### Dimension 5: Figure Quality (`references/forbidden-patterns.md`)
- Vector format, legible font size after scaling, color-blind-safe palette.
- Self-contained captions opening with the key takeaway.
- Labels and notation in figures match the Method text and subsection titles.

### Dimension 6: Banned AI-Tone and Em-Dash Scan (`references/forbidden-patterns.md`)
- Scan the entire target text (never sample).
- **Em-dashes (`—`, `---`)** used as sentence connectors: `MAJOR` (or `ERROR` from `check_draft.py`).
- **Banned AI-tone vocabulary** (`innovative`, `pioneering`, `revolutionary`, `transformative`, `delve`, `underscore`, `pave the way`, `profound challenges`, `notably`, `yielding`, trailing `, enabling/enhancing ...` participial clauses): `MAJOR` if 3+ occurrences, `MINOR` otherwise.

### Section-by-Section Check
Consult `references/section-guides.md` for section-specific structural expectations when reviewing full sections.

## Severity Taxonomy and Integrity Rules

- **CRITICAL:** blocks submission (broken logic chain, unsupported headline claim, missing key ablation/baseline, irreproducible Method gap, fabricated citation, page-limit violation).
- **MAJOR:** reviewers will flag in round 1 (undefined/inconsistent terminology, vague Method steps, missing topic sentences in 3+ paragraphs, em-dashes, 3+ AI-tone hits, missing attribution ablation).
- **MINOR:** local polish (single grammar/article slip, minor phrasing tightening).

**Integrity rules (run silently before emitting):**
1. Every finding must quote exact text from the draft (never fabricate quotes or give vague complaints).
2. Every `CRITICAL` and `MAJOR` finding must include a concrete, actionable fix.
3. Never inflate pure taste preferences into `CRITICAL`.
4. Score (1-10) must match findings: `9-10` requires `0 CRITICAL` and `<= 2 MAJOR`; any `CRITICAL` forbids `PASS` / `Ready to submit`.

## Output Format (with AutoResearch Gate Verdict)

```markdown
### Gate Verdict
- Status: `PASS` | `NEEDS_REVISION` | `BLOCKED`
- Counts: CRITICAL: <n> | MAJOR: <m> | MINOR: <k> | check_draft ERRORs: <e>
- Top 3 fixes first:
  1. ...

### Dimension 1: Macro Logic
| # | Quoted Text / Location | Severity | Finding & Concrete Fix |
|---|---|---|---|

### Dimension 2: Writing Clarity & Terminology
...

### Dimension 3: English Grammar
...

### Dimension 4: LaTeX Format
...

### Dimension 5: Figure Quality
...

### Banned AI-Tone & Em-Dash Scan
- ...

### Score (1-10) & Recommendation
- Score: <x>/10 — <Ready to submit | Needs targeted revision | Needs major revision>
```

Gate criteria:
- `PASS`: `0 CRITICAL`, `0 check_draft ERRORs`, and `<= 2 MAJOR` (or meets user's explicit Goal).
- `NEEDS_REVISION`: fixable prose, clarity, terminology, formatting, or framing issues.
- `BLOCKED`: missing real experimental data, ablations, citations, or mechanism details that only the author can supply.
