# Analysis playbook

The MCP answers "what did the counters say". This file answers "what does it
mean, and what should exist as a result". Every gap skill runs this pass after
the counters. None of it is optional.

A run that stops at the counters has done nothing an operator could not do by
reading the JSON.

## The four tests

Run each against the window. A test that fires becomes a finding with a
mechanism attached. A test that stays silent is named as checked, because
silence is also evidence.

### 1. Attribution — agent behaviour, or harness behaviour?

A repeat, a burst, or a retry is not automatically a habit. Pull the raw calls
and compare payloads and timestamps before calling it waste.

- Same payload twice inside a minute: dispatch duplication. The fix lives in the
  harness, and a rule telling the agent to stop repeating would be wasted, because
  the agent never chose to repeat.
- Same payload hours apart: a workflow that keeps needing the same answer. That
  is an extraction candidate, and the agent did choose it.

Say which one a repetition is. `repeat_rate` alone cannot tell you.

### 2. Coverage — does the metric see the agent it is ranking?

A zero is only a zero if the pipeline could have recorded a non-zero. Before
reporting `edit_churn: 0` or `empty_calls: 0`, confirm the busiest agent's tool
names reach that metric at all.

Method: take the tool names in `get_tool_usage`, take the tool names present in
the metric's own output, and diff them. A name in one and absent from the other
is a blind spot. The metric's zero is then published as **unmeasured**, never as
clean.

Tool names are spelled per agent. `write_file` and `Write` are different keys;
an index that matches one silently drops the other.

### 3. Detector disagreement

When two tools disagree about the same quantity, neither is authoritative. Show
both, name the likely reason, and never average them. A detector that reports
zero empty calls while raw rows are empty is a bug in the detector, and the
finding is the detector.

### 4. Price completeness

Sum the agent-minutes of every model returning a zero cost with no token row.
That total is unmeasured work. It belongs in the header next to real spend, not
in a footnote, because it changes what "cost per minute" means.

## From numbers to artefacts

Each of the three gaps ends in something fileable, runnable, or reviewable. A
verdict that ends in a sentence about a number is unfinished.

| Gap | The pass must produce |
|---|---|
| Environment | A named check, the class of mistake it stops, and the count of past sessions it would have failed |
| Waste | Calls removed, an estimated cost, and the interface of the thing replacing them |
| Workflow | A file path for the skill and the trigger sentence that fires it |

Worth is affected sessions times the per-session saving, not anomaly size. A 24%
repeat rate on a tool used twice a day is smaller than a 5% rate on the burst
that opens every session.

## The three shapes worth defaulting to

Most windows yield one of these. Reach for them before inventing a shape.

**A lint rule.** Fires on a file or a diff, costs nothing at run time, cannot be
skipped. Right for conventions visible in the artefact: naming, frontmatter,
import order, a required field. Best evidence is a rule whose violation already
exists in the archive's own files.

**A CLI or helper.** Right when the same probe opens session after session. The
tell is duplicate *categories* of command, not duplicate strings: workspace
layout, git state, interpreter discovery, test entry point. One command printing
all four removes the class, including the duplication that follows it.

**A skill.** Right when what is missing is a decision procedure rather than a
check. Cheapest to write, weakest to enforce. Use it only when no earlier rung
of the mechanism ladder applies.

## What this pass does not do

It names shapes; it does not build them. Naming a check, an interface, or a skill
path is the end of analysis. Writing the file, running the codemod, and editing
config belong to `gap-encode`, which the operator starts by hand, one row at a
time.

It also does not invent the conditions of its own reading. The window, the
exclusions, and any constraint such as "count only FTCD" or "ignore subagent
sessions" come from the operator. If the operator stated none, use the default
and say so in the header; if the operator stated some, apply exactly those and
attribute every number to them.

## Writing the conclusion

Every section ends in one claim, and the claim carries its own falsifier: the
observation that would prove it wrong. A conclusion without a falsifier is the
table above it, said again in prose.

Two more rules:

- Prefer the claim that survives the harsher of two readings of the data.
- When the data supports a mechanism but not the choice among rungs, propose the
  cheapest rung that would *fail* on a real past session. A mechanism that cannot
  be proven to fail has not been chosen, only imagined.
