---
name: gap-report
description: "Detailed AgentsView account of a stated window: per-agent, per-project, per-tool, and per-session facts with their evidence. Use for /gap-report."
disable-model-invocation: true
---

# Gap report

States what happened, then what it means. Proposals belong to `gap-review`.

The report has two layers and both are required. Layer one is what the counters
said. Layer two is what the counters imply, and it is the reason the report
exists.

## Steps

1. Fix the window and the two counts.
   Take the window from the operator when one is stated, exactly as stated.
   Default when nothing is stated: last 3 days, `Asia/Shanghai`; 1 week is the
   standing alternative. Never widen a stated window, and never add conditions
   the operator did not state.
   Done when the header names both the intersecting and the opening session
   counts, and says where the window came from.

2. Inventory.
   `get_activity_report` with `sessions_limit: 100`.
   Done when agent, project, model, peak concurrency, and the session table are
   captured.

3. Spend.
   `get_usage_summary` for the daily and model breakdown, then
   `get_session_usage` on the three costliest sessions.
   Done when each top session carries `peak_context_tokens` and its costliest
   request.

4. Tools.
   `get_tool_usage` for the ranking, `get_recent_edits` for file-level churn.
   Done when repetition and churn each have a number with a denominator, **and**
   the coverage test in the playbook has been run against both. A churn index
   that cannot see the busiest agent's tool names reports unmeasured, not zero.

5. Quality and friction.
   `get_quality_signals`, then `get_friction_digest` for every day in the
   window, then `list_friction_patterns`.
   Done when the scored-session count, the grade distribution, and each day's
   friction summary appear, with missing days marked missing. Label every health
   score and calibration delta a heuristic, and print the denominator it was
   computed on.

6. Lineage.
   `get_child_sessions` on the largest parent, `get_term_trends` on two or three
   terms the window is about.
   Done when subagent versus continuation counts are separated.

7. Assemble the facts.
   Done when every section carries its numbers and every rate carries its
   denominator.

8. Derive.
   Read `../../references/analysis-playbook.md` and run all four tests. Then, for
   each of the three gaps, state the artefact the data calls for: a named check,
   a replacement interface, or a file path for a skill.
   Done when each conclusion names the rung of the mechanism ladder it sits on
   and the observation that would falsify it.

9. Reconcile.
   List every quantity that two tools reported differently, with both values.
   Done when no pair is silently resolved by picking one.

## Sections

| Order | Section |
|---|---|
| 1 | Window and counts |
| 2 | Agents and models |
| 3 | Projects |
| 4 | Spend and its concentration |
| 5 | Tool mix and repetition |
| 6 | Quality and calibration |
| 7 | Friction by day |
| 8 | Sessions worth naming |
| 9 | Conclusions, each with its falsifier |
| 10 | Limits of the data |

## Boundaries

Facts and their measurement come first; conclusions come after, and each one
carries the observation that would prove it wrong. A recommendation of the form
"you should do X" belongs in `gap-review` — what belongs here is "the data
implies a check that would have caught X, and here is the session where it would
have fired".

Name sessions by `session_id`. Read a session's text only through
`get_session_overview`, or `get_messages` around a specific ordinal.
