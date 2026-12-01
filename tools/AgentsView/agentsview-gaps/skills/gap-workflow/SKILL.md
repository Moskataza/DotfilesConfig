---
name: gap-workflow
description: "Find a step the agent keeps re-deriving: corrections, workarounds, friction patterns, missing success criteria, short prompts. Returns skills to add or retune with the trigger wording each needs."
---

# Workflow gap

The same instruction gets written twice, or the same correction arrives twice.

## Read

| Signal | Tool |
|---|---|
| Daily friction | `get_friction_digest` per day in the window |
| Recurring patterns | `list_friction_patterns` |
| Prompt quality | `get_quality_signals` |
| How a decision was reached | `search_sessions`, then `get_messages` around the ordinal |
| Whether a term is spreading | `get_term_trends` |

## Judge

A workflow gap exists when one of these holds:

- The same correction or workaround appears on separate days.
- `missing_success_criteria_count` or `short_prompt_count` is non-zero and the
  calibration block shows those sessions finishing less often.
- A pattern's `session_count` has grown past one.
- A decision needed a search to reconstruct, so the reasoning never landed
  anywhere durable.

## Derive the skill

A theme is not a skill. Two entries about the same subject mean the subject keeps
coming up; a gap exists only if the same *step* was re-derived. Open the
neighbouring turns with `get_messages` and quote the sentence that got rebuilt.

Before writing anything, check the catalogue: search the installed skills for the
subject. If one exists, the gap is its description — say so and give the
retuned description rather than a new file.

Then write the artefact, not its title:

| Field | What it must contain |
|---|---|
| Path | Absolute path of the new or retuned `SKILL.md` |
| Trigger | The user sentence that should fire it, in the words a user would type |
| Body | The instruction that was missing, at least one concrete step |
| Fires on | One past `session_id` where the skill would have changed the outcome |

The trigger sentence is the part that decides whether the skill ever runs, so
write it before the body and keep the user's words in it, not the topic name.

## Return

One line per gap: the step being re-derived, whether it needs a new skill or a
retuned one, the trigger wording that would fire it, and the evidence triple.

Two shapes only. A skill that does not exist yet, or an existing skill whose
description did not fire. Name the file path in both cases.

Read `../../references/search-recipes.md` before hunting for the underlying
decision. Semantic search is off, so a keyword and regex pair does the work.
