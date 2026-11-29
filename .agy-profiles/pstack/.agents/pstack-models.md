# pstack model configuration

Per-role model overrides for pstack skills. Each pstack SKILL.md names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. A value of `inherit-parent` or `auto` runs that role on the parent session's model (`invoke_subagent` omits `Model`); an alias entry in a panel list still counts toward that panel's fan-out. `session hook: off` stops the supported runtime's pstack routing hook from injecting the poteto-mode mandate; any other value, or no line, leaves it on. Setting `PSTACK_SESSION_HOOK=off` in the environment also keeps the hook off on Antigravity when the runtime passes the variable to its hooks.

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
