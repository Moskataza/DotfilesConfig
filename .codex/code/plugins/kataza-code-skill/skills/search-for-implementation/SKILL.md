---
name: search-for-implementation
description: For an active complex coding task, search the local repository, existing libraries, open-source code, partial implementations, and authoritative documentation; save reusable sources with exact provenance for subsequent coding, without updating domain docs.
---

# Search for implementation

**Scope:** Gather practical implementation resources for the modules/functions identified by `clarify-the-implementation-flow`. This is source acquisition for coding, **not** domain model maintenance.

## Inputs

Take the current plan/module map from the conversation or an optional `flow.md` in the implementation workspace. If absent, establish the necessary module/function checklist briefly; do not demand a permanent spec.

## Search and acquisition

1. Examine the current repository, dependencies, examples, and internal utilities first.
2. Find current official library/API docs, examples, and versioned references.
3. Search for a compatible direct open-source implementation. Prefer the upstream/original source.
4. If no suitable direct implementation exists, search for *partial* implementations matching individual clarified modules/functions and evaluate the gap.
5. If code does not exist, retrieve the standards, official API contracts, source documentation, and explanations needed to implement the clarified workflow from first principles.
6. For each candidate, classify as `reuse`, `adapt`, `wrap`, `learn-from`, or `build`. Stop searching when further results are unlikely to affect the implementation decision.

## Download and provenance rules

- Download/clone **only** sources needed for implementation. Resolve a parent from a **user-designated path for the current project** or that project's `.kataza-code.toml`, per `references/working-artifacts.md`. Write to `<materials-parent>/<task-slug>/sources/`, never `~/.codex`, plugin files, or a global fallback. Before acquiring sources, state the destination; if no parent is designated, return source links and request one before downloading. Never blindly paste or execute web code.
- Pin a commit/tag/package version where possible, record exact URL, relevant file/symbol/section, acquisition time, license, dependency/security risks, and what it will be used for.
- Respect licenses and attribution. Do not copy code when terms are unclear or incompatible; use a documented clean implementation instead.
- Where downloads are not permitted, preserve direct URLs and accurate source references rather than inventing local files.
- Keep a concise source index only if material was found/downloaded or a follow-on coding step needs one. Save `source-index.md` beside the task's `sources/` directory in the **project-chosen** materials parent, not in a global workspace. If no parent is configured and no file was downloaded, share references in chat.

## Output for `$kataza-code-skill:code-with-information`

For each module/function, provide: implementation approach, source pointer, version, actual reused portion (if any), adaptation work, and uncertainties. If no code exists, provide a documentation-grounded implementation outline.

**Do not** write research findings into `CONTEXT.md`, `GLOSSARY.md`, `docs/adr/`, or unrelated permanent domain documents. Sources saved for implementation are working references, not domain knowledge artifacts.

## Integration with Matt Pocock

This is an explicitly invoked Kataza implementation technique, not a parallel `implement`, `tdd`, `code-review`, or `domain-modeling` skill. Apply the installed Matt Pocock coding disciplines when available; do not copy or edit the Matt plugin files. Do not attempt to auto-invoke other user-invoked Kataza stages.
