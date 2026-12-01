# Gap taxonomy

Read-only. The operator maintains this file. Skills cite it and never rewrite
it.

Three gap concepts, two scopes.

## Concepts

**Environment gap.** A check that would have caught a mistake does not exist.
Evidence lives in retry bursts with no failures, file-level edit churn, retries
concentrated in sessions that compacted, and edits to the same file from
several sessions. The output is a list of missing checks, each naming the class
of historical error it would have stopped.

**Mechanical waste.** Effort that a script would do once and repeat for free.
Evidence lives in a high `repeat_rate`, a large call count shared by few
sessions, and requests whose input dwarfs their output. The output is a list of
extractions, each with the call count it removes.

**Workflow gap.** A step the agent keeps re-deriving. Evidence lives in
corrections, workarounds, patterns from the friction log, missing success
criteria, and short prompts. The output is a list of skills to add or retune,
each with the trigger wording it needs.

## Scopes

| Scope | Test | Lands at |
|---|---|---|
| Project | The pattern appears in one repository | `<repo>/.dsh/skills/`, repo lint config, hooks, CI |
| Global | The pattern appears in two or more projects or two or more machines | `~/.agents/skills/`, global `AGENTS.md`, user-level scripts |

Scope is a claim about reach, so it needs a comparison across projects or
machines. `gap-review` writes the scope field. The three concept skills supply
the comparison numbers and stop there.

## Mechanism ladder

Strongest first. Stop at the first rung the situation allows.

1. Make the bad state unrepresentable: types, one owner per piece of state, a
   deleted old path.
2. A lint or CI check whose message names the correct form.
3. A canonical helper, codemod, or script.
4. A runtime check.
5. A test.
6. A document or skill.

Rung 6 is for judgement calls that no mechanism can enforce. A rule written
there with nothing behind it is a reminder, and reminders get skipped.

## Proving a mechanism

A new check is not done when it exists. It is done when it fails on a real past
mistake. Find that case through the archive, name its `session_id`, and keep the
command that reproduces the failure.
