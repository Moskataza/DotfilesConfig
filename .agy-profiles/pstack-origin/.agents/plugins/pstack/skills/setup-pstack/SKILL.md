---
name: setup-pstack
description: Configure which Antigravity models pstack uses per role and whether the SessionStart routing hook runs. Writes the profile model override sheet. Use for /setup-pstack, "configure pstack models", "pstack budget", or changing pstack's model choices.
---

# Setup pstack

Write `${AGY_PROFILE_DIR:-~/.agy-profiles/pstack-origin}/.agents/pstack-models.md` to set pstack's Antigravity `Model` per role and control the `SessionStart` hook.

## Valid model values

Antigravity's `invoke_subagent` `Model` parameter accepts only these values:

- `inherit-parent` (or `auto`): omit `Model` so the subagent inherits the parent session's model.
- `pro`: highest-capability tier for deep debugging, hardest reviews, and strongest judgment.
- `flash`: balanced tier for routine workers, panel diversity, and review passes.
- `flash_lite`: lightest tier for trivial mechanical tasks and low-cost checks.

## Steps

### 1. Resolve target sheet path and load current state

Use `${AGY_PROFILE_DIR:-~/.agy-profiles/pstack-origin}/.agents/pstack-models.md` (fall back to `~/.gemini/config/pstack-models.md` only when no profile directory is set). If the file exists, read it and treat its current role lines and `session hook:` value as the starting point. Drop any retired role lines not listed in step 4.

### 2. Choose preset and session hook policy

Use `ask_question` to ask the user for a preset (and show the current values if a sheet already exists):

- `balanced (Recommended)` — inherit parent for main playbooks, `pro` for strongest judgment and thermos, `flash` for no-comments, diverse panel (`inherit-parent, pro, flash`).
- `max quality` — `pro` for bug-fix, perf-issue, hillclimb, judgment, and strongest judgment; `inherit-parent, pro, flash` for panels.
- `low cost` — `inherit-parent` for main playbooks, `flash` for workers and reviewers, `flash_lite` for no-comments and cross-judge fallback.

Also ask via `ask_question` whether to keep the `SessionStart` routing hook `on` (default) or `off`, and whether to customize any individual role line.

### 3. Validate values

Every value in every role line must be one of `inherit-parent`, `auto`, `pro`, `flash`, or `flash_lite`. For panel roles (`arena runners`, `arena cross-judge pool`, `interrogate reviewers`), comma-separate entries; each entry in `arena runners` and `interrogate reviewers` spawns one subagent. Reject any unknown model token and ask again.

### 4. Write the sheet

Overwrite `${AGY_PROFILE_DIR:-~/.agy-profiles/pstack-origin}/.agents/pstack-models.md` so re-runs stay idempotent:

```markdown
# pstack model configuration

Per-role model overrides for pstack skills on Antigravity CLI (`agy`). Delete a line to fall back to the skill default. `inherit-parent` or `auto` omits `Model` on `invoke_subagent`. `session hook: off` disables the `SessionStart` routing hook; any other value leaves it on. Setting `PSTACK_SESSION_HOOK=off` also disables the hook.

feature, refactoring: inherit-parent
bug-fix: inherit-parent
perf-issue: inherit-parent
hillclimb: inherit-parent
judgment and prose: inherit-parent
strongest judgment: pro
arena runners: inherit-parent, pro, flash
arena cross-judge pool: pro, flash, flash_lite
swarm workers: inherit-parent
interrogate reviewers: inherit-parent, pro, flash
thermos reviewers: pro
no-comments reviewer: flash

session hook: on
```

### 5. Confirm

Report the written path and note that `session hook:` changes take effect on the next `agy` session.

### 6. Offer a verification skill (optional)

Check whether the workspace already has a project verification skill under `.agents/skills/verify-*/`. If not, ask once via `ask_question` whether to generate one with `/create-verification-skill`. If yes, run `/create-verification-skill`. If no, move on.

### 7. Offer a formal verification skill (optional)

Check whether the workspace already has a formal verification skill under `.agents/skills/`. If not, ask once via `ask_question` whether to generate one with `/create-formal-verification-skill`. If yes, run `/create-formal-verification-skill`. If no, finish.
