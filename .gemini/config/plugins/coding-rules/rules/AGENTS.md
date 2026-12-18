# Global Coding & Reuse Rules

## Project Map (Auto-Init & Self-Correct)
- On the first code-editing task in a repository that lacks a `## Top-Level Map` in its root `AGENTS.md`, run `ast-grep outline` on top-level source directories (or inspect top-level dirs) and add a concise 5–10 line `## Top-Level Map` to the repo's `AGENTS.md` (create it if absent; append without overwriting existing rules).
- Whenever you add, move, or remove a top-level module or notice the Map is outdated, update `## Top-Level Map` in the same task.

## Local Reuse Lookup (Bounded)
- Before creating any new file, class, or non-trivial function, check `## Top-Level Map` first, then run **2–3 targeted local lookups** within the current repo: `ast-grep outline <dir|file>` for structure, `ast-grep run` for syntax patterns, or `rg` for literal names.
- Open only the specific matched files/line ranges—do not scan unrelated files or call external web/MCP search unless explicitly asked.
- Before writing new code, state a 2-line check in your reply:
  `Checked: <paths/command>` | `Decision: reuse | extend | copy-isolate | new (<brief reason>)`

## Core Engineering Discipline (Karpathy)
- **Think before coding**: Surface assumptions and tradeoffs before editing; stop and ask if requirements are ambiguous.
- **Simplicity first**: Write the minimum code needed. Never create abstractions for single-use code; if reusing forces adding branch flags to an existing function, prefer copy-isolate.
- **Surgical changes**: Touch only lines directly required by the task; do not refactor unrelated code.
- **Goal-driven execution**: Define a concrete verification check (test or command) and iterate until it passes.
