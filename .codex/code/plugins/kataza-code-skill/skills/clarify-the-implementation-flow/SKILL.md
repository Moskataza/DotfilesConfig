---
name: clarify-the-implementation-flow
description: For a complex coding implementation, clarify the right abstraction level, module boundaries, interfaces, technology choices, and execution order before writing code. This is an implementation working method, not a domain-documentation skill.
---

# Clarify the implementation flow

**Scope:** Help Codex implement nontrivial code. This is an operational step inside an implementation session, **not** a domain-modeling or ADR-writing workflow.

## When to use

Use on user invocation or when a complex implementation needs explicit decomposition: new module, multiple interacting components, unfamiliar algorithm, substantial dependency choice, or difficult integration. Skip for straightforward one-file fixes where the flow is already evident.

## Procedure

1. Identify observable behavior, acceptance criteria, non-goals, and implementation constraints.
2. Inspect the actual repository and its instructions. Reuse existing abstractions rather than imagining a new architecture.
3. Select the **right level of abstraction**: responsibility, data and control flow, interface contracts, and failure behavior. Expand to function level only where helpful for code implementation.
4. Identify modules/functions that should exist or change, their inputs/outputs, ownership, dependencies, and testing seams.
5. Map each component to likely technologies, libraries, APIs, and project patterns. Explicitly flag choices that require source research.
6. Give the end-to-end execution sequence and a practical implementation order; identify uncertainties and validation strategy.
7. Hand the module/function checklist and specific research questions to `$kataza-code-skill:search-for-implementation` or proceed to direct coding if research adds no value.

## Working artifacts

By default, return the plan **in the conversation**. Only save `flow.md` when persistence is useful and the **current project has explicitly designated a materials parent** (one-off user instruction or repository-root `.kataza-code.toml`). Use `<materials-parent>/<task-slug>/flow.md` per `references/working-artifacts.md`. If none is designated, do not create directories or invent a global default; keep the flow in chat and request a parent only when writing is needed.

**Do not** automatically update a project's `CONTEXT.md`, `GLOSSARY.md`, `CONTEXT-MAP.md`, `docs/adr/`, or other domain knowledge base. A technical choice discussed during planning is **not** automatically a durable architectural decision. Do not create permanent in-repository specs/records unless requested.

**Outcome:** a code-oriented module/function map, implementation flow, research targets, and testable acceptance criteria—not new domain documentation.

## Integration with Matt Pocock

This is an explicitly invoked Kataza implementation technique, not a parallel `implement`, `tdd`, `code-review`, or `domain-modeling` skill. Apply the installed Matt Pocock coding disciplines when available; do not copy or edit the Matt plugin files. Do not attempt to auto-invoke other user-invoked Kataza stages.
