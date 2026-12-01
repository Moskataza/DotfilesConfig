---
name: gap-env
description: "Judge whether checks are missing: lint, CI, hooks, file-level edit churn, retry bursts without failures. Returns a Project or Global gap list with the historical error each check would stop."
---

# Environment gap

A mistake happened twice and nothing fails when it happens again.

## Read

| Signal | Tool |
|---|---|
| Health, calibration, compaction | `get_quality_signals` |
| File-level churn | `get_recent_edits` |
| Retry bursts | `get_tool_usage` |
| Single expensive session | `get_session_usage` |
| Who edited the file | `search_sessions` on the path |

`get_quality_signals` reports `edit_churn` at zero while `get_recent_edits`
shows one file edited seventeen times. Read both; the aggregate hides
per-file repetition.

## Judge

A gap exists when one of these holds:

- A file gathers edits from several sessions inside the window.
- Retries run high while the failure rate stays at zero, so the repetition
  comes from the call shape rather than an error.
- Sessions that compacted score far below the rest, per the calibration block.
- A failing request spends far more input than output.

For each gap, name the check that would have failed: a lint rule, a hook, a CI
job, or a type change.

## Derive the check

A symptom is not a gap. The gap is the check that would have failed, so name it
concretely enough that `gap-encode` can write it later without asking again:

| Field | What it must contain |
|---|---|
| Trigger | The file, diff, or tool call the check runs on |
| Message | The sentence it prints, naming the correct form |
| Class | The kind of mistake it stops, in one phrase |
| Hits | How many past sessions it would have failed, counted, not guessed |

Run the attribution test in `../../references/analysis-playbook.md` before
writing any of it. A repeat caused by duplicate dispatch is not stopped by a
rule the agent obeys.

Choose the rung from the mechanism ladder in `../../references/gap-taxonomy.md`,
and prefer the rule that fires on an artefact over the rule that asks for care.

## Scope

Project when one repository shows it. Global when two or more projects or two or
more machines show it. Give the comparison that decided it.

This skill proposes the scope from that comparison; `gap-review` records it. A
row with no comparison is Project.

## Return

One line per gap: the check, the class of mistake it stops, the hit count over
past sessions, the evidence triple, and the scope. `gap-review` turns these into
ledger rows.

A line whose check is `edit_churn` or `empty_calls` equal to zero must first pass
the coverage test: a metric that cannot see the busiest agent's tool names has
measured nothing, and the line says **unmeasured** rather than clean.
