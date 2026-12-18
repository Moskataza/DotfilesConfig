---
name: writing-mode
description: Unified CS top-venue academic writing orchestrator (ovlf profile only). Combines award-paper innovation taste, foolproof Method clarity, minimal early-defined terminology, author-wording preservation, LaTeX-native hygiene, and opt-in AutoResearch reviewer self-check loops. Use for /writing-mode or any paper drafting, reframing, polishing, or iterative self-review task.
---

# Writing Mode

Orchestrator for the `ovlf` academic writing suite. Sibling skills live at `../<name>/SKILL.md` from this file.

## Writing Constitution (Non-Negotiable)

Every draft, rewrite, or polish under `writing-mode` obeys four rules:

1. **High-Taste Innovation Narrative:** Bring out the genuine insight and research taste. Credit specific prior work, expose a concrete gap and its cause, state the key observation directly, and position against the closest work. Never write like an incremental patch on a naive baseline.
2. **Foolproof Clarity (Especially Method):** A reader must grasp what the system does in one pass. Present plain intuition and execution order (`input -> steps -> output`) before formal equations. Name concrete mechanisms, never empty abstractions ("module processes state").
3. **Minimal & Early-Defined Terminology (Keep Domain Anchors):** Use as few coined terms and single-use acronyms as possible, and define every non-standard concept or symbol in plain words at or before its first use. Keep established technical terms fixed across the paper (never rotate synonyms), and prefer crisp consensus domain anchors (e.g., `CLS- and Patch-token`) over verbose generic paraphrases.
4. **Concise Top-Venue Prose + Author Meaning Lock:** One message per paragraph, topic sentence first, explicit sentence-to-sentence logic, no em-dashes (`—`/`---`) as connectors, no AI-tone fluff or trailing `-ing` participial clauses. **Keep clear author wording and established technical terms**; never fabricate numbers, baselines, citations, or mechanisms, and explicitly flag any edit that shifts claim strength or scope.

## Conflict Resolution Across Skills

- **Taste (`bestpaper-writing`) vs. Author Wording (`academic-polish`):** Decide by task intent. New drafts and story reframing follow `bestpaper-writing` while preserving established terms and verified facts. Local polishing follows `academic-polish` with light-touch edits.
- **Top-Venue Register vs. Foolproof Clarity:** Decide by section. Abstract & Introduction optimize for sharp narrative taste under the Term Budget; Method optimizes for effortless comprehension (`research-paper-writing`) written in crisp top-venue English.

## Intent Router (Load Only What Fits)

Do **not** force multi-round auto-iteration by default. Match the user's request to one route:

| User Intent | Primary Owner Skill | Playbook |
|---|---|---|
| Draft or reframe Title / Abstract / Introduction / Story / Figures | `../bestpaper-writing/SKILL.md` | `playbooks/draft-and-reframe.md` |
| Draft or clarify Method, pipeline intuition, or paragraph flow | `../research-paper-writing/SKILL.md` | `playbooks/method-clarity.md` |
| Draft or tighten Experiments / Related Work / Conclusion | `../bestpaper-writing/SKILL.md` + `../research-paper-writing/SKILL.md` | `playbooks/draft-and-reframe.md` |
| Polish existing text, remove AI tone, or rewrite Chinese draft → top-venue English | `../academic-polish/SKILL.md` | `playbooks/scoped-polish.md` |
| Audit a draft as a top-venue reviewer (no direct rewrite) | `../paper-reviewer/SKILL.md` | Run `paper-reviewer` directly |
| **User explicitly requests iterative self-check / AutoResearch loop until Goal is met** | `writing-mode` + `paper-reviewer` + owning writer | `playbooks/autoresearch-loop.md` |

## LaTeX-Native Discipline

Assume `.tex` manuscripts may be edited locally (Overleaf MCP may or may not be present):
- Edit only the target section/passage; never overwrite unrelated preamble, macros, or sections.
- Preserve `\cite{}`, `\ref{}`, `\eqref{}`, `\label{}`, math environments, and author-defined macros verbatim unless fixing a reported bug.
- Use non-breaking ties (`ResNet~\cite{...}`, `Fig.~\ref{...}`, `Eq.~\eqref{...}`), vector figures, and booktabs tables.
- When Overleaf MCP tools are available in the session and the user asks to sync with Overleaf, use them directly; otherwise work on local `.tex` / `.md` files.

## Deterministic Tools

When working on Abstract/Intro/full drafts in `.tex` or `.md`, you may run:
- `python3 ../bestpaper-writing/scripts/check_draft.py <file>` (catches em-dashes, AI habits, connector density, trailing participial clauses, abstract S1 length/`, which` bundling, hollow prefixes like `Extensive experiments`, `novel` overuse, and S4/S5 perspective-vs-mechanism overlap)
- `python3 ../bestpaper-writing/scripts/style_metrics.py <file>` (award-paper corpus percentile metrics)
- `python3 ../bestpaper-writing/scripts/find_exemplars.py --para <function> --type <L*>` (60-paper award corpus lookup)
- `python3 ../bestpaper-writing/scripts/check_figures.py <main.tex>` (LaTeX figure/caption hygiene)

## Response Style

Keep meta-commentary brief. Lead with the deliverable (draft, polished text, or review), followed only by actionable notes (changed claims/meaning, `[TODO]` gaps, or deterministic check results).
