---
name: framework-patterns
description: Evaluate architecture boundaries with source-backed design principles and select minimal patterns from a version-pinned research index.
user-invocable: false
---

# Framework Pattern Selection

Start from inspected project code, concrete change requirements, scope, and exclusions.
Do not consult reference patterns for a trivial task already served by direct calls.

For a consequential module boundary or architecture critique, read the relevant rules in
[the Ousterhout design reference](references/ousterhout-design.md), installed at
`/home/kataz/.claude/skills/framework-patterns/references/ousterhout-design.md`.
Use its source-backed principles as diagnostic questions, not a mandatory architecture.
Identify the observed complexity, the hidden decision and its owner, and caller obligations.
Compare a direct baseline with one materially different option when the choice warrants it.
Explain which complexity disappears, which moves, and any new coupling or operational cost.
Validate the recommendation with one concrete change walkthrough and a test seam.
Keep this reasoning proportional to task depth; no new layer is a valid recommendation.
Explicit scope and exclusions still govern; principles never authorize project edits.

When an architecture choice warrants comparison, use Read on the relevant sections of
[the style index](references/styles.md), installed at
`/home/kataz/.claude/skills/framework-patterns/references/styles.md`.
Do not load all upstream sources or research notes by default.

Select zero, one, or two relevant styles, not a mandatory template.
Explain the current problem each choice solves, its cost, and a simpler alternative.
Preserve explicit ownership, data contracts, dependency direction, and lifecycle.
For an extension, name its caller, explicit import/config/registration wiring,
and a test seam; file creation alone does not activate behavior.

Treat the index as provisional research, not verified upstream behavior.
Separate inspected project facts, reference summaries, and design assumptions.
Retain the selected reference's known gaps; never promise compatibility from analogy.
If references cannot be read, disclose that limit and design from project evidence.
