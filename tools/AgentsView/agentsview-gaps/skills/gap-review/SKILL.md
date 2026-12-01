---
name: gap-review
description: "Turn AgentsView facts into a pending ledger of gaps, ordered by severity, each with scope and evidence. Use for /gap-review."
disable-model-invocation: true
---

# Gap review

Facts become candidates. Every row starts Pending; only the operator moves it.

## Steps

1. Fix the window. Default: the last 3 days, `Asia/Shanghai`.
   Done when the header carries `from`, `to`, `observed_at` and both session
   counts.

2. Gather the three analyses.
   Call `gap-env`, `gap-waste`, `gap-workflow`.
   Done when each returned lines carrying a numerator over a denominator **and**
   a named artefact: the check, the interface, or the skill path. A line with a
   number and no artefact is not a candidate; drop it or finish the derivation.

3. Set scope.
   Read `../../references/gap-taxonomy.md` for the test.
   Done when every row names Project or Global and the comparison that decided
   it. A row with no comparison is Project.

4. Order by severity.
   Read `../../references/ledger-format.md` for the ordering.
   Done when the table is sorted and every row carries its numbers.

5. Emit the ledger.
   Columns from `ledger-format.md`. States all Pending.
   Done when the ledger is on screen and nothing was written to disk.

## Output

One markdown table, then one line of counts by concept and scope.

Do not summarise the rows in prose. The table is the deliverable, and a
paragraph repeating it costs the operator a second read.

## Boundaries

This skill produces candidates. Wording, files, and mechanism choices belong to
`gap-encode`, and the state column stays Pending until the operator edits it.
