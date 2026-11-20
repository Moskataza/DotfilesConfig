# Complex implementation workflow (not a document-production pipeline)

```text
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
