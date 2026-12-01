---
name: gap-overview
description: "Quick AgentsView scan for a window. Answers whether the environment needs a check, whether a tool call should become a script, and whether a skill is missing. Use for /gap-overview."
disable-model-invocation: true
---

# Gap overview

One screen, three answers. Answers are judgements, not counter values: each one
names the mechanism that should exist and the evidence that would make it fail.

Detail goes to `gap-report`; candidates go to `gap-review`.

## Steps

1. Resolve the window.
   Take it from the operator whenever one is stated: a span, a week, one day, or
   explicit bounds. Use exactly what was said and change nothing about it.
   Default when nothing is said: **the last 3 days**, `Asia/Shanghai`. One week is
   the other standing option.
   Done when the header has `from`, `to`, `observed_at`, `timezone`, and one line
   naming where the window came from: operator or default.

2. Read the inventory and the spend.
   `get_memory_status`, `get_activity_report`, `get_usage_summary`.
   Done when the header table has sessions, agent minutes, output tokens, cost,
   and the model and project counts.
   Read `../../references/mcp-query-contract.md` for the bounds rule.

3. Read the three signals.
   `get_quality_signals`, `get_tool_usage`, `get_friction_digest` for each day in
   the window.
   Done when each signal has a number or a stated absence.

4. Run the four tests.
   Read `../../references/analysis-playbook.md`. Run attribution, coverage,
   detector disagreement, and price completeness against the numbers from
   steps 2 and 3.
   Done when each test is either fired with its evidence, or named as checked
   and silent.

5. Answer the three questions.
   Call `gap-env`, `gap-waste`, `gap-workflow`, passing the test results.
   Done when each returns a one-line verdict whose number is followed by a
   named mechanism — a check, a script, or a skill — not by a recommendation.

6. Close with the gaps in the data.
   List the days missing a friction digest, any empty compaction body, and every
   metric step 4 found unmeasured.
   Done when every absence that shaped a number is named as an absence, not
   explained away and not filled in.

## Output

| Section | Content |
|---|---|
| Header | Window and its source, observed at, timezone, excluded sources |
| Numbers | One table: agent, minutes, cost, scored sessions, health, completion |
| Verdicts | One line each for environment, tool, skill: number, then mechanism |
| Gaps | What the archive could not answer |

Keep it to one screen. A table that needs scrolling belongs in `gap-report`.

A verdict that ends at its number is a failed run. "301 repeats / 1217 calls" is
a measurement; "301 repeats, of which the sampled pairs are duplicates 6 seconds
apart, so the missing check is a dispatch guard in the harness" is a verdict.

## Boundaries

This skill reports and judges. It does not choose, build, or land anything. The
operator states the window and any conditions on it; nothing here infers either.
Candidates belong to `gap-review`, and wording changes belong to `gap-encode`,
which the operator starts.
