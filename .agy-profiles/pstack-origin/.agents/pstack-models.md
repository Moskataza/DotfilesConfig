# pstack model configuration

Per-role model overrides for pstack skills on Antigravity CLI (`agy`). Each pstack `SKILL.md` names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. `inherit-parent` or `auto` runs that role on the parent session's model (`invoke_subagent` omits `Model`). `session hook: off` disables the `SessionStart` routing hook; any other value, or no line, leaves it on. Setting `PSTACK_SESSION_HOOK=off` in the environment also disables the hook.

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
