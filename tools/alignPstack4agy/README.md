# alignPstack4agy

Aligns official `cursor/plugins/pstack` from `https://github.com/cursor/plugins` to an Antigravity CLI (`agy`) profile with zero external dependencies (Node.js 20+ ESM and `git`).

By default, `alignPstack4agy` targets an isolated profile at `~/.agy-profiles/pstack-origin` (overridable via `AGY_PSTACK_ORIGIN_DIR` or `--target`) and never writes to the target profile unless you pass `--apply`.

## What it does

1. **Fetch**: Sparse-checks out `pstack/` from `cursor/plugins` into `${XDG_CACHE_HOME:-~/.cache}/alignPstack4agy/cursor-plugins`.
2. **Transform & Adapt**: Copies upstream skills and assets into a staging directory, strips `agents/`, `automations/`, and `.cursor-plugin/` by default, runs 7 declarative adaptation rules across `skills/` (Cursor frontmatter stripping, model sheet path, `.cursor/skills/` paths, Antigravity brain transcript paths + `worktree-audit.sh`, interaction primitives, `cursor-team-kit` replacements, and Cursor model slugs), overlays Antigravity hooks, `agy-tools.md`, and an Antigravity-native `setup-pstack/SKILL.md`, injects the platform-adaptation block into `poteto-mode/SKILL.md`, and writes `.align-manifest.json`.
3. **Validate & Audit**: Checks `.antigravity-plugin/plugin.json`, `hooks.json`, `SKILL.md` size and mapping link, `agents/` policy, executes `./hooks/session-start.sh` in ON and OFF modes, and runs a residual Cursor pattern audit across `skills/`.
4. **Review-before-apply (`plan` -> `sync --apply`)**: `plan` (and `sync` without `--apply`) runs the entire pipeline in a temporary directory, reports rule counts, skill diff (added/removed/changed), validation status, and residual Cursor audit findings, and makes zero writes to the target profile. `sync --apply` atomically swaps the validated staging directory into `<target>/.agents/plugins/pstack`, moves the prior install to `pstack.prev`, and creates `<target>/.agents/pstack-models.md` only if missing.

## Usage

```bash
# 1. Preview changes, rule counts, validation, and residual Cursor audit (zero writes)
./bin/alignPstack4agy.mjs plan

# Machine-readable JSON plan report
./bin/alignPstack4agy.mjs plan --json

# sync without --apply also runs the review-only plan workflow
./bin/alignPstack4agy.mjs sync

# 2. Commit the aligned plugin atomically to ~/.agy-profiles/pstack-origin
./bin/alignPstack4agy.mjs sync --apply

# Pin to a specific git ref or commit SHA
./bin/alignPstack4agy.mjs plan --ref <sha-or-tag>
./bin/alignPstack4agy.mjs sync --apply --ref <sha-or-tag>

# Align from a local pstack checkout (offline)
./bin/alignPstack4agy.mjs plan --source-dir /path/to/plugins/pstack

# Inspect current install and cache state
./bin/alignPstack4agy.mjs status

# Compare installed version and skills against upstream
./bin/alignPstack4agy.mjs diff

# Re-run validation, hook checks, and residual Cursor audit on the installed plugin
./bin/alignPstack4agy.mjs verify

# Restore the previous install from pstack.prev
./bin/alignPstack4agy.mjs rollback
```

## Options

| Flag | Default | Purpose |
|------|---------|---------|
| `--target <dir>` | `$AGY_PSTACK_ORIGIN_DIR` or `~/.agy-profiles/pstack-origin` | Target Antigravity profile directory |
| `--cache-dir <dir>` | `~/.cache/alignPstack4agy/cursor-plugins` | Sparse-checkout cache directory |
| `--ref <git-ref>` | `origin/main` | Git ref, tag, or commit SHA to check out |
| `--source-dir <dir>` | none | Local `pstack/` directory; skips git fetch |
| `--include-agents` | `false` | Preserve upstream `agents/` directory |
| `--apply` | `false` | Required for `sync` to write to the target profile |
| `--dry-run` | `false` | Alias for non-applying `plan` preview |
| `--json` | `false` | Emit JSON output for `plan`, `check`, non-applying `sync`, and `verify` |

## Tests

```bash
npm test
```
