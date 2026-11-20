---
name: code-with-information
description: Implement a complex coding task based on an agreed module/function flow and inspected existing code or official documentation, using targeted reuse, safe adaptations, and verification. This is an implementation skill, not a documentation-persistence skill.
---

# Code with information

**Scope:** Write and verify the actual implementation, using the working flow and retrieved source references. This is an implementation method, **not** a requirement to maintain permanent domain documentation.

## Inputs

Accept the flow and source references directly from conversation context or from the **current project's designated materials parent** (`<materials-parent>/<task-slug>/flow.md`, `source-index.md`, retrieved source files). Resolve the parent as defined in `references/working-artifacts.md`; never assume a global `$CODEX_HOME` workspace. Do not require specific permanent `docs/implementation/` files just to begin coding. Normal production code and tests still belong in the actual repository.

## Implementation sequence

1. Confirm local repository state, existing contracts, and exact call sites.
2. For each needed component, choose `reuse`, `adapt`, `wrap`, or `implement-from-docs`. Inspect the actual source and licensed API before using it.
3. Implement in coherent, testable vertical slices, using existing project conventions. Avoid unnecessary new modules or abstractions.
4. Preserve invariants, error behavior, and compatibility; check any dependency or license obligations.
5. Use focused tests, type checks, build runs, and/or experiment checks during the implementation loop. Add regression tests for changed behavior.
6. Review final diff and validate actual observed outcomes. Do not claim a test passed unless run.
7. Keep only legally necessary source attribution and useful code comments in the final codebase. Implementation working notes are not automatically permanent documentation.

## Exit

Report changed behavior, important code locations, significant reuse/adaptation decisions, test results, and unresolved risks. When a **complex** implementation is finished and verified, recommend `$kataza-code-skill:implementation-handoff` as an optional final step for *selective* durable knowledge transfer.

**Do not** proactively update `CONTEXT.md`, `GLOSSARY.md`, `docs/adr/` or substitute this skill for Matt Pocock's `domain-modeling`. The code itself, tests, and necessary in-code/license notes are primary results.

## Integration with Matt Pocock

This is an explicitly invoked Kataza implementation technique, not a parallel `implement`, `tdd`, `code-review`, or `domain-modeling` skill. Apply the installed Matt Pocock coding disciplines when available; do not copy or edit the Matt plugin files. Do not attempt to auto-invoke other user-invoked Kataza stages.
