# Antigravity tool mapping for cursor/plugins/pstack

Antigravity CLI (`agy`) loads the aligned pstack plugin manifest, skills, and `SessionStart` hook. Resolve every Cursor tool, model, skill, and path named by `cursor/plugins/pstack` through this file.

## Tool actions

| Cursor / pstack action | Antigravity equivalent |
|------------------------|------------------------|
| `Read` | `read_file` |
| `Write` | `write_file` |
| `StrReplace` | `edit_file` |
| `Shell` | `run_command` (and `manage_task` to inspect, send input to, or kill background tasks) |
| `Grep` | Run `rg` via `run_command` |
| `Glob` | Run `rg --files` or `fd` via `run_command` |
| `Task` (dispatch a subagent) | `invoke_subagent` with `TypeName`, `Role`, `Prompt`, `Model`, and `Workspace` |
| Dispatch N parallel `Task` calls | N `invoke_subagent` calls in one turn; end the turn with no more tool calls to wait for completion |
| Continue or steer a subagent | `send_message` with `Recipient` set to the subagent's `conversationId` and `Message` |
| List or stop subagents | `manage_subagents` with `Action: "list"`, `"kill"`, or `"kill_all"` |
| `TodoWrite` (track playbook steps) | `update_steps` with the full `steps` array (`title` 2-6 words, `status`: `pending`, `in_progress`, `done`, `skipped`, `failed`, max 12 items). Keep an uncommitted `todo.md` checklist when verbatim playbook steps exceed 12 items. |
| `AskQuestion` | `ask_question` with `questions` (`question`, `options`, `is_multi_select`) |
| Invoke a skill (`/command` or skill name) | `read_file` on the skill's `SKILL.md` path from `<skills>`. Read `poteto-mode/SKILL.md` in full: Antigravity's native loader truncates inline skill bodies at 24,000 bytes. |
| Schedule a recurring check or timer | `schedule` with `DurationSeconds` or `CronExpression` and `Prompt` |
| Search web / fetch URL | `search_web`, or `curl` via `run_command` |
| Call an MCP tool | Call the declared MCP tool directly |

## Paths and transcripts

| Cursor path or convention | Antigravity equivalent |
|---------------------------|------------------------|
| `.cursor/skills/` (project skills) | `.agents/skills/` (or `~/.gemini/config/skills/` globally) |
| `.cursor/rules/` / `AGENTS.md` | `AGENTS.md` or `GEMINI.md` in the workspace, or `~/.gemini/config/AGENTS.md` globally |
| Cursor agent transcripts | `~/.gemini/antigravity-cli/brain/<conversation-id>/.system_generated/logs/transcript.jsonl` |

## Subagent policy

Official `cursor/plugins/pstack` delegates to `poteto-agent` and specialist plugin agents. On Antigravity:

- By default `alignPstack4agy` strips `agents/` because Antigravity loads plugin agents without write/shell/MCP tools and bills them at custom-agent rates.
- Map `poteto-agent` (and any subagent that edits files, runs shell commands, or calls MCP tools) to `TypeName: "self"`.
- Map read-only reviewers, researchers, and explorers (`readonly: true`) to `TypeName: "research"`. If a read-only reviewer needs `run_command` or MCP tools, use `TypeName: "self"` and instruct it in `Prompt` not to modify files.
- `invoke_subagent` runs asynchronously by default; no `run_in_background` flag is needed.
- Worktree isolation maps to `Workspace: "share"` (shared git worktree-style copy) or `Workspace: "branch"` (isolated clone), or an explicit `git worktree add` path in `Prompt`.
- Always pass the absolute path to `poteto-mode/SKILL.md` in the subagent's `Prompt` and tell it to read the file in full with `read_file`.

## Model names

Cursor pstack skills reference Cursor/Claude model aliases (such as `sonnet`, `opus`, `haiku`, `gpt-5`, `composer`). Antigravity's `invoke_subagent` accepts only the `Model` enum: `inherit`, `flash_lite`, `flash`, and `pro`.

- Read the model override sheet at `${AGY_PROFILE_DIR:-${AGY_PSTACK_ORIGIN_DIR:-$HOME/.agy-profiles/pstack-origin}}/.agents/pstack-models.md` (fallback: `~/.gemini/config/pstack-models.md`) before dispatching subagents for `poteto-mode`, `arena`, `interrogate`, `swarm`, `thermos`, or `no-comments`.
- Map `inherit-parent` or `auto` by omitting `Model` (or passing `inherit`).
- Map fast/cheap worker or reviewer roles to `flash` or `flash_lite`.
- Map high-judgment roles (`strongest judgment`, `thermos reviewers`, deep debugging) to `pro`.
- For multi-model panels (`arena`, `interrogate`), use distinct values from the sheet (for example `inherit-parent`, `pro`, `flash`) and note when seats share a model family.

## Cursor team kit and driver skills

| Cursor skill or tool | Antigravity equivalent |
|----------------------|------------------------|
| `cursor-team-kit` `/deslop` | Use `deslop` if present in `<skills>`; otherwise review `git diff` directly to remove dead comments, redundant guards, and AI slop before committing. |
| `control-cli` | Run the CLI or TUI directly via `run_command` and verify real stdout, stderr, and exit codes. |
| `control-ui` | Use a project verification skill under `.agents/skills/verify/` (or drive the UI with browser/CLI tools). |

## Session routing hook

Antigravity executes `./hooks/session-start.sh` on `SessionStart`. The hook emits an `injectSteps` `systemMessage` JSON payload containing `hooks/session-start-agy.md` unless `PSTACK_SESSION_HOOK=off` is set or `pstack-models.md` contains `session hook: off`.
