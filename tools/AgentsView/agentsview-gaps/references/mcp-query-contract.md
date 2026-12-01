# MCP query contract

Every gap skill reads through these tools. The mapping is fixed so two runs of
the same window return the same numbers.

## Signal to tool

| Signal | Tool |
|---|---|
| Inventory | `get_activity_report` |
| Spend | `get_usage_summary` |
| Cost spike | `get_session_usage` |
| Comparison | `compare_usage` |
| Repetition | `get_tool_usage` |
| Edit churn | `get_recent_edits` |
| Output volume | `get_tool_calls` |
| Health and calibration | `get_quality_signals` |
| Friction | `get_friction_digest`, `list_friction_patterns` |
| Lineage | `get_child_sessions` |
| Topic drift | `get_term_trends` |
| History lookup | `search_sessions`, `search_content` |

Field names come from each tool's schema, not from a cached list here.

## Window

Pass `preset: custom` with RFC3339 bounds and `timezone: Asia/Shanghai`. The
`day` preset starts at UTC midnight, which lands mid-afternoon locally.

The window is operator input. When the operator states a span, use exactly that
span: do not round it to whole days, do not extend it "for coverage", and do not
attach conditions the operator did not state. Default only when nothing was
stated: **last 3 days**, with **1 week** as the standing alternative.

A window shorter than a day is too small to support a rate. Report its counts as
counts, mark the rates low-sample, and do not carry a verdict that depends on
them.

Two counts differ, and a table labels which it uses. **Intersecting**: the
session overlaps the window, which is how `list_sessions` filters, so a session
started earlier still appears. **Opening**: `started_at` falls inside.

## Reading rules

1. An empty field is not a missing fact. Query a second tool family before
   writing "no data". Context pressure reads null on `get_quality_signals` but
   arrives as `peak_context_tokens` on `get_session_usage`.
2. `get_recent_edits` takes no date arguments. Trim by `edits[].timestamp`;
   its default range covers the whole archive.
3. `get_tool_calls` requires `session_id`. To filter by tool across sessions,
   read `get_tool_usage` for the tool ranking, then walk the window's session
   list with `get_tool_calls` per session and aggregate.
4. `search_content` excludes the last ten minutes unless `include_active` is
   true. Its `matched_words` field disagrees with its own results, so judge
   relevance from `snippet` and `score`.
5. Pass `activity_cutoff` back on every page after the first.
6. Past 14 days, split the window by agent across subagents; keep aggregates.
7. **Zero needs a coverage proof.** Before reporting any count as zero, confirm
   the metric could have seen a non-zero. Tool names are spelled per agent, so
   an index keyed on `Write` or `Edit` silently drops `write_file` and
   `edit_file`. Diff the tool names in `get_tool_usage` against the names the
   metric reports; a missing name makes the zero **unmeasured**.
8. **Two values for one quantity are both reported.** Session totals, cost, and
   token counts come from differently-filtered queries and differ by whole
   sessions. Print both, name the likely cause, never average.
9. **Every score is a heuristic with a denominator.** `avg_health_score`,
   `completed_rate`, and the calibration deltas are computed over
   `scored_sessions`, not over all sessions. Print the ratio. Exclude the
   calling session and any still-open session from outcome denominators before
   quoting a completion rate.

## Exclusions

Repetition statistics exclude calls whose tool name starts with
`mcp__agentsview__`, and exclude the calling session. Record the exclusion in the
output header. Without it, each review inflates the next one's waste numbers.

## What the archive cannot answer

| Limit | Effect |
|---|---|
| Semantic search | `semantic` and `concepts` fail; `hybrid` degrades to keyword. Use keyword plus regex, and say so. |
| Compaction bodies | `get_compaction_summaries` returns empty. Report that compaction happened, never its content. |
| Friction digests | One per completed local day. A missing day reports as no data; a neighbouring day never stands in. |
| Model pricing | A model with no price row reports unpriced, not zero. |
| Freshness | Every response warns about staleness. Record `observed_at` from `get_memory_status`. |

## Evidence shape

Every candidate row carries a triple: `session_id`, tool name, and the two
numbers that make a rate. A rate with no denominator is not evidence.
`get_session_overview` supplies context; widening `get_messages` is the fallback.
