# AgentsView gaps

Reads the local AgentsView archive through its MCP server and reports where
effort leaks, then turns one approved finding into a mechanism.

## What it does

The archive already records every session, tool call, token, and cost. These
skills query it four ways, each a step further than the last.

| Skill | Trigger | Result |
|---|---|---|
| `gap-overview` | `/gap-overview` | One screen: numbers plus three verdicts |
| `gap-report` | `/gap-report` | Sectioned facts for a window |
| `gap-review` | `/gap-review` | A pending ledger of gaps |
| `gap-encode` | `/gap-encode` | One approved row landed and proven |

Three of them run in the background. `gap-env`, `gap-waste`, and `gap-workflow`
each own one concept and are called by the review and overview steps.

## Two layers

The counters are the first layer, and reading them is not analysis. The second
layer — attribution, coverage, detector disagreement, price completeness — is in
`references/analysis-playbook.md`, and every skill runs it. A run that stops at
the counters has done nothing an operator could not do by reading the JSON.

## The three gaps

| Gap | Question it answers |
|---|---|
| Environment gap | Which check, were it present, would have caught this mistake? |
| Mechanical waste | Which call would a script do once and repeat for free? |
| Workflow gap | Which step does the agent keep re-deriving? |

Each lands at Project scope when one repository shows it, and Global scope when
two or more do.

## Requirements

The AgentsView MCP server must be mounted as `agentsview`. Every skill reads
through it and says so when a tool is missing rather than falling back to the
CLI, whose output shape differs.

## Limits

The archive cannot answer everything, and the skills report the shortfall
instead of filling it.

| Limit | Behaviour |
|---|---|
| Semantic search not configured | Keyword and regex only, stated in the output |
| Compaction bodies empty | Reports that compaction happened, never its content |
| A day with no friction digest | Reports no data for that day |
| A model with no price row | Reports cost as unpriced |

## Safety

`gap-overview`, `gap-report`, and `gap-review` write nothing. `gap-encode`
proposes in full, stops, and writes only after approval, one row per run.

The ledger's state column belongs to the operator. No skill sets a row to
Approved.
