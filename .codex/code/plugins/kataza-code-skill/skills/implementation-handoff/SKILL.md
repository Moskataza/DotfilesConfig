---
name: implementation-handoff
description: After complex code is implemented and verified, prepare a minimal decision transfer for Matt Pocock's domain-modeling. Never directly edit glossary or ADRs from this skill.
---

# Implementation Handoff — Kataza → Matt `domain-modeling`

This is a **post-implementation decision-transfer adapter**, not Matt's generic session `handoff`, and not an alternate domain writer. Use only after a complex code change has been implemented and its verification status is known. If verification failed or did not run, state the limitation and do not assert that a candidate decision is finalized.

## Procedure

1. Inspect the actual final diff, affected interfaces, tests and outcomes. Identify the real choices that survived implementation; proposed but abandoned choices are not decisions.
2. Read `../../references/decision-transfer-contract.md` and inspect the current repository's existing `CONTEXT.md`, `CONTEXT-MAP.md`, and `docs/adr/` as applicable. Respect project configuration by `setup-matt-pocock-skills` and avoid duplicating existing records.
3. Classify possible entries as `GLOSSARY_CANDIDATE`, `ADR_CANDIDATE`, `OTHER_REFERENCE`, or `NO_RECORD`.
   - `GLOSSARY_CANDIDATE`: a durable business/domain concept or semantics; never API symbols, file paths or implementation trivia.
   - `ADR_CANDIDATE`: an *implemented* choice that is (a) hard to reverse, (b) surprising without context, and (c) resulted from a genuine alternative trade-off. All three conditions must hold.
   - Otherwise keep the evidence in code, tests, commit or PR history (or discard ephemeral working notes).
4. If no domain-worthy candidates exist, return **No durable knowledge updates warranted**. Do not manufacture an ADR or force document creation.
5. For remaining candidates, produce the minimal transfer payload described in `../../references/decision-transfer-contract.md`, including exact code/test evidence paths and observed verification. Remove secrets and sensitive information. The payload is a *proposal*, not a decision record.
6. If installed and available in the current Codex session, invoke or delegate the payload to **Matt Pocock's model-invoked** `domain-modeling` skill. The canonical plugin-qualified name is `$mattpocock-skills:domain-modeling` for `mattpocock-skills@mattpocock`; if Matt was installed as a standalone skill it may be `$domain-modeling`. Discover the actual installed name rather than assuming the integration exists. Request that Matt re-evaluate the candidates according to its currently installed instructions, confirm canonical terminology and only then write accepted `CONTEXT.md` / ADRs.
7. If you cannot actually invoke Matt's skill, **do not edit domain files yourself** and do not claim completion. Return a copyable prompt containing the payload and the detected or suggested Matt skill name; optionally save `decision-transfer.md` to `<project-chosen-materials-parent>/<task-slug>/` when useful and when that project has designated a destination as described in `references/working-artifacts.md`. Without an explicit project destination, return the payload in chat; never write into a global `.codex` workspace.
8. Report which candidates were accepted, rejected or pending, and distinguish actual verified writes from a prepared transfer. Never claim Matt ran without evidence.

## Guardrails

- This Skill never writes `CONTEXT.md`, `GLOSSARY.md`, `CONTEXT-MAP.md`, or `docs/adr/` directly.
- It is independent of Matt's user-invoked `handoff`, which summarizes a conversation for another session rather than persisting a domain model.
- Routine implementation choices, unverified assumptions, library names, source downloads, test output and temporary plans do **not** belong in domain records.
- Do not claim to programmatically chain two user-invoked skills. Matt's `domain-modeling` is a model-invoked discipline if installed and enabled; otherwise provide a manual handoff.
