# Project-scoped implementation materials (not domain records)

**Source of truth for the materials parent: the current project, not `$CODEX_HOME` and not the plugin installation directory.** A project may specify its parent in a repository-root `.kataza-code.toml`, or the user may give an explicit materials parent for the current task. No global path or fallback is configured by this plugin.

## One-time setup

Prefer `$kataza-code-skill:setup-kataza-code-skill` once per project. It inspects the repository and existing Matt configuration without modifying it, asks the user for a **project-specific** parent, then creates **only** `.kataza-code.toml` and optionally the parent directory after approval. `scripts/setup_project.py` performs safe, read-only inspection by default and never overwrites an existing config. See `docs/project-setup.md`.

## Optional project configuration

At the repository root, a *user-created* file may specify:

```toml
# <repository>/.kataza-code.toml
[workspace]
materials_parent = "./research-materials" # relative to repo root
```

An absolute path is also accepted; e.g. `materials_parent = "/workspace/safe-materials/cage"`. The directory is **not** automatically created just because the config exists. A user-specified current-task location takes priority over this project default. In both cases explain the resolved destination before writing or downloading.

### Resolution rules

1. **Current task path specified by user** (explicitly in their request) wins for the current task; it does not rewrite project config.
2. Otherwise read `<repo>/.kataza-code.toml` and resolve `workspace.materials_parent` (relative to the real repository root, or as an absolute path).
3. If neither is supplied, keep the implementation plan in the conversation. Before downloading or writing implementation materials, ask the user to choose a parent directory. **Never silently fall back to `~/.codex/`, `~/.codex/code/data`, `/tmp`, or the plugin folder.**
4. Only create directories or write files once the destination has been identified and the operation is authorized. The user may choose a directory inside or outside the repository. Do not overwrite existing material without an explicit reason or approval.
5. A stable `<task-slug>` is an immediate subdirectory of the resolved parent. Do not invent a new project-level parent for each stage.

## Task materials layout (only when needed)

```text
<project-chosen-materials-parent>/
  <task-slug>/
    flow.md                # optional modules / functions / technology outline
    sources/               # vetted source snapshots / reference documentation
    source-index.md        # URL, revision, license, reuse decision
    notes.md               # optional intermediate notes
    decision-transfer.md   # optional post-implementation candidate shortlist
```

The first three Kataza Skills are implementation techniques, **not** a documentation requirement. For small tasks or when only conversation context is needed, create no working files. `implementation-handoff` likewise may produce zero candidates and no files.

Production code, tests and legally required attribution belong where the project requires them, not necessarily in the materials folder. The materials folder is **not** automatically included in version control; if inside the repository, follow project rules for tracking or `.gitignore`. It is never an automatic Domain/ADR store.

Never execute downloaded code automatically; inspect licenses and provenance. Preserve original links and revisions; do not claim downloads succeeded without verifying actual files.

## Validation helper

```bash
# From any directory, point at the project and task to check the destination (read-only).
python3 scripts/resolve_materials_parent.py --repo /path/to/project --task gradient-bridge

# Explicit one-off destination overrides project config (does not rewrite it).
python3 scripts/resolve_materials_parent.py --repo /path/to/project --task gradient-bridge --parent /my/chosen/parent

# Create the task directory only when explicitly requested.
python3 scripts/resolve_materials_parent.py --repo /path/to/project --task gradient-bridge --create
```

The helper is optional. It prints the final absolute path, or exits with a clear error if no parent has been supplied. `--create` performs a real filesystem write; only use it when the user authorizes creating the working directory.
