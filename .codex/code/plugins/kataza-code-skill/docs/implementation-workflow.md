# Complex implementation workflow (not a document-production pipeline)

```text
Kataza: setup-kataza-code-skill (once per project; explicit)
                |
Matt: requirement/spec/issue (optional)
                |
  Kataza clarify (optional) -> repository-informed module/tech plan
                |
  Kataza search  (optional) -> exact code/docs + source provenance
                |
  Kataza code             -> implemented + verified code
                |
  Matt tdd / code-review / pr, as appropriate
                |
  Kataza implementation-handoff (optional, completed complex changes only)
                |
  Matt domain-modeling (if installed; independently qualifies and persists)
```

The first three are implementation techniques and may be used separately. A one-file fix should normally use Matt's existing engineering flow directly. A Kataza Skill must not auto-write to `CONTEXT.md`, `CONTEXT-MAP.md`, `GLOSSARY.md`, or `docs/adr/`. It may write code, tests, legally necessary notices, and *optional* isolated working references.

Never invent a domain decision to complete the flow. `implementation-handoff` may produce zero candidates. A handoff payload is not an ADR. See `../references/decision-transfer-contract.md`.

## Project-owned materials destination

The first three skills may work entirely in the chat. If they need to save implementation notes, downloaded sources or indexes, use the parent folder **designated by the active project**, not any global Codex directory. The project may set `workspace.materials_parent` in `.kataza-code.toml`, or the user may give an explicit parent for the task. If neither exists, do not create working files or download code until a destination is selected. See `../references/working-artifacts.md`.
