# Playbook: Scoped Polish & CN-to-EN Top-Venue Rewrite

Use when the user has existing English or Chinese prose and wants cleaner top-venue wording without hijacking their structure or meaning.

## Steps

1. **Read owner skill:** Read `../../academic-polish/SKILL.md` and `../../academic-polish/references/term-and-meaning-lock.md`.
2. **Classify scope (Class A-D):** Confirm the edit is bounded to the requested paragraph/section. Never expand a single-paragraph polish into a whole-paper rewrite.
3. **Preserve author wording & terms:**
   - Keep clear author sentences untouched.
   - Lock all established technical terms, method names, datasets, numbers, and LaTeX commands (`\cite`, `\ref`, equations, macros).
4. **Polish or rewrite CN → EN:**
   - For English: fix grammar, tighten wordiness, strip AI-tone tells (`../../academic-polish/references/ai-tone-guardrails.md`), remove em-dash connectors, and calibrate overclaiming verbs (`../../academic-polish/references/academic-phrasebank.md`).
   - For Chinese drafts: extract the core proposition, restore explicit English causal/contrastive links, unpack stacked nominalizations into verbs, and render in crisp CS top-venue prose.
5. **Meaning-diff verification:** Compare sentence by sentence against the original. Flag any edit that changes scientific meaning, claim strength, or scope.
6. **Deliver:** Return the drop-in polished text plus a brief change note separating `Pure language` edits from `Meaning/scope check needed`.
