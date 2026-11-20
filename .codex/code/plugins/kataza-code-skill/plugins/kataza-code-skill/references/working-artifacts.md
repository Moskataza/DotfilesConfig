# Ephemeral implementation workspace

Only save working files when the task needs them (long code research, downloads, multi-session work, or user request). The workspace is NOT the project's glossary or ADR store.

```text
${KATAZA_IMPLEMENTATION_WORKDIR:-$CODEX_HOME/kataza-implementation-work}/
  <repo-id>/<task-slug>/
    flow.md                # optional module/function/technology map
    sources/               # vetted snapshots, snippets, docs
    source-index.md        # URL, immutable revision, license, reuse decision
    notes.md               # optional scratch
    decision-transfer.md   # optional post-code candidate shortlist
```

Default `$CODEX_HOME` is `~/.codex`. A source reference may be a URL only if downloads are unavailable; never claim a file was saved unless the actual path exists. Do not auto-execute downloaded code, respect licensing, and keep source caches isolated from the target repository's import and build paths.

Use task-specific paths and normal cleanup rules. Project production code, tests, legally required source notices, and user-requested files still belong in the repository. Source notes and task plans do **not** automatically become Domain artifacts.
