---
name: gap-encode
description: "Land one approved ledger row as a check, script, or skill, after showing the full artefact for approval and proving it fails on a real past session. Use for /gap-encode."
disable-model-invocation: true
---

# Gap encode

One approved row at a time. Two phases with a stop between them.

## Phase 1: Proposal

1. Pick the row.
   Read the ledger and take one row whose state is Approved.
   Done when the row ID and its text are quoted back.

2. Choose the rung.
   Read the mechanism ladder in `../../references/gap-taxonomy.md`.
   Done when the chosen rung is named and the rung above it is ruled out with a
   reason.

3. Write the artefact in full.
   A lint rule, a script, a type change, or a `SKILL.md`. Full text, not an
   outline.
   Done when the artefact can be read end to end in the reply.

4. Name the blast radius.
   Search the archive for sessions the new check would have failed.
   Done when at least one real `session_id` is named, or the proposal says the
   search found none.

5. State the rollback.
   Done when the reply names the file to delete or the config line to revert.

6. Stop.
   Done when the proposal is on screen and nothing was written.

## Phase 2: Execution

Runs only after the operator approves the proposal.

7. Write the artefact to its absolute path.
   Done when the file exists and reads back identical to the proposal.

8. Prove it fails.
   Run the check against the historical session from step 4.
   Done when the command, its output, and the exit code are shown.

9. Report.
   Done when the reply states the path, the proof, the rollback, and that the
   ledger row is now Landed.

## Proposal checklist

Six items, all required: row ID and text, rung plus the rung above ruled out,
the full artefact, the absolute path, the blast radius with `session_id`, the
rollback.

A proposal missing one is not ready to approve.

## Boundaries

Phase 2 touches exactly one row. A second row needs a second run, which is how
the operator keeps control of the sequence.

When the artefact is a skill, follow the writing rules already loaded for skills:
frontmatter with kebab-case `name` and a `description` that leads with its
trigger.
