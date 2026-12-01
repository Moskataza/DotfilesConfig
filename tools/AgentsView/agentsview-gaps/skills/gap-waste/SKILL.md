---
name: gap-waste
description: "Find effort a script would do once: identical calls, high repeat rate, calls concentrated in few sessions, requests whose input dwarfs their output. Returns extractions with the calls each would remove."
---

# Mechanical waste

Work the agent redoes by hand.

## Read

| Signal | Tool |
|---|---|
| Tool ranking and repetition | `get_tool_usage` |
| Per-call detail and output size | `get_tool_calls` per session |
| Request-level cost | `get_session_usage` with `breakdown_sort: cost` |
| Model or project comparison | `compare_usage` |

## Judge

A call earns extraction when one of these holds:

- `repeat_rate` is high on a tool with many calls, so the same command runs
  again and again inside a session.
- Many calls concentrate in few sessions, meaning one workflow dominates.
- A request's input token count dwarfs its output by two orders of magnitude.
  The context is being re-read to produce almost nothing.
- A tool's `result_length` is large and its results are read once.

## Derive the extraction

A repeat rate is a symptom. Before proposing anything, run the attribution test
in `../../references/analysis-playbook.md`: identical payload seconds apart is
dispatch duplication and belongs to the harness, while identical payload hours
apart is work the agent chose to redo and belongs to a helper.

Then price it. The estimate that orders the list is

    saving ≈ calls removed × tokens per call × price per token

not the repeat rate. A high rate on a tool called twice a day loses to a low
rate on the burst that opens every session.

Describe the interface, not the idea. Wording is all this stage owes; building it
is `gap-encode`'s job and it runs only when the operator starts it.

| Field | What it must contain |
|---|---|
| Name | The command or function, as it would be invoked |
| Inputs | What the caller supplies |
| Output | What it prints, and roughly how much of it |
| Removes | The call category it makes unnecessary, with the count |

Group by command *category* rather than exact string. Layout, git state,
interpreter discovery, and test entry point recur with different words and are
one helper.

## Return

One line per extraction: the count it removes first, then the call pattern, the
evidence triple, and the interface that replaces it. A pattern with no count is
a hunch, and a pattern with no interface is a complaint.

Exclude calls whose tool name starts with `mcp__agentsview__`, and the calling
session. Otherwise each review inflates the next.

`gap-review` turns these into ledger rows. The script itself is `gap-encode`
work.
