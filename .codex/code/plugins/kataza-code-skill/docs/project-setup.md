# Project setup (`setup-kataza-code-skill`)

This is a **once-per-project**, explicit-on-invocation initializer. It intentionally mirrors Matt Pocock's setup behavior (explore → propose → confirm → write) without duplicating Matt's issue-tracker or domain setup.

## Invocation

Start Codex with the `code` profile in the desired project, then invoke:

```text
$kataza-code-skill:setup-kataza-code-skill
```

The skill inspects `AGENTS.md`, Git root, pre-existing `.kataza-code.toml` and the Matt docs to avoid interfering with them. It proposes a **project-owned** `workspace.materials_parent`. It asks for the parent location only when missing; it must not pick a parent silently.

The ONLY mandatory project artifact is `.kataza-code.toml`, and only when explicitly approved:

```toml
[workspace]
materials_parent = "./research-materials"
```

Absolute paths are allowed for outside-repo materials with explicit confirmation. One-off per-task path overrides the project default without rewriting the config. Task directories and intermediate documents are created only when needed later; setup never creates `flow.md`, source snapshots or ADRs.

## Helpers

The CLI helper is deliberately dry-run by default:

```bash
# Read-only inspection; does not write anything.
python3 scripts/setup_project.py --repo /path/to/repo

# Preview an explicitly selected parent; still read-only.
python3 scripts/setup_project.py --repo /path/to/repo --parent './research-materials'

# After confirming path and changes with the user:
python3 scripts/setup_project.py --repo /path/to/repo --parent './research-materials' --apply --create-parent

# Explicit outside-repository parent, after separate approval:
python3 scripts/setup_project.py --repo /path/to/repo --parent '/data/my-project-materials' --apply --create-parent --allow-external

# Re-run to verify; safe and idempotent:
python3 scripts/setup_project.py --repo /path/to/repo
```

`--apply` refuses to overwrite an existing config with a different location; change that value via a user-reviewed edit. The script never edits `.gitignore`, `AGENTS.md`, `docs/agents/`, Domain/ADR or plugin files. If an in-repo materials directory should remain untracked, ask before changing `.gitignore`. Re-running setup does not reset a project's sources or decisions.

## Coordination with Matt Pocock

- Kataza setup: owns **only** `.kataza-code.toml` and optionally an empty materials parent directory.
- Matt setup: owns project issue-tracker, triage and domain configuration under `docs/agents/` and possibly an agent instruction reference.
- Matt `domain-modeling`: decides whether completed implementations warrant changes to glossary or ADR files, **not** part of project setup.
- The two setup skills may run independently and in either order. Neither should overwrite the other's configuration.

## Project layout after setup

```text
repo/
  .kataza-code.toml
  src/ ...                  # existing source, untouched
  docs/agents/ ...          # if Matt is configured; untouched
  research-materials/       # only if requested, initially empty
```

Later a task might create `research-materials/gradient-bridge/{flow.md,sources/,source-index.md,notes.md,decision-transfer.md}` as needed. The first three implementation skills do not require those files.
