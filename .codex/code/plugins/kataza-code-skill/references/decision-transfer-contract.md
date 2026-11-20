# Decision transfer contract — Kataza implementation-handoff → Matt domain-modeling

The payload is a **candidate shortlist** assembled *after code is implemented*; it is not a command to write an ADR, and no candidate is required.

## Eligibility

- **GLOSSARY_CANDIDATE:** canonical business/domain concept was actually clarified or modified; do not put implementation details in glossary.
- **ADR_CANDIDATE:** evidence shows the choice is **hard to reverse**, **surprising without context**, **and a genuine trade-off with alternatives**. All three required; otherwise omit it.
- **OTHER_REFERENCE / NO_RECORD:** file locations, usual library use, functions, APIs, tests, searches, experiments or speculative notes; keep outside domain records.

## Minimal YAML payload (illustrative only)

```yaml
project: <repository-root-or-name>
implementation: <completed change>
verification:
  - command: <real command>
    observed: <actual result or not-run>
candidates:
  - category: ADR_CANDIDATE
    title: <consequential decision>
    implemented_choice: <actual implemented behavior>
    alternatives_considered: [<genuine alternatives>]
    tradeoff: <why this option>
    reversal_cost: <actual future cost>
    surprising_without_context: <why a future engineer would question it>
    evidence:
      code: [<path:line-or-symbol>]
      tests: [<path:test>]
    status: proposed-to-matt
```

If no candidates: `candidates: []`. Strip credentials and secrets. Use repository-relative paths when possible. Reference existing design docs/ADRs rather than duplicating them.

## Routing

1. Discover Matt's installed `domain-modeling` Skill; canonical plugin-qualified name is `$mattpocock-skills:domain-modeling` if installed from official plugin `mattpocock-skills@mattpocock` (or `$domain-modeling` for standalone).
2. Ask Matt to **requalify** each candidate against its current glossary, `CONTEXT-MAP.md` and ADR acceptance rules; Matt chooses whether and where to write.
3. If Matt isn't installed/available, return an explicit **copyable prompt** and optional working-area payload. Report `pending`, not `completed`.
4. `Matt handoff` is for next-session context; do not substitute it for `domain-modeling`.

Source: https://github.com/mattpocock/skills/tree/main/skills/engineering/domain-modeling
