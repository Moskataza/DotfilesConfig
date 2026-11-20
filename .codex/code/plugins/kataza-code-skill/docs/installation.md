# Install kataza-code-skill alongside Matt Pocock — Codex

This package targets Codex CLI/desktop versions that support the plugin/marketplace feature. The canonical manifest is `.codex-plugin/plugin.json`; the root `plugin.json` is a synchronized portability copy. No MCP server or hook is bundled.

## Recommended: marketplace-ready ZIP

Unpack `kataza-code-skill-marketplace-v0.3.3.zip` to any directory, for example `~/kataza-local/`:

```text
~/kataza-local/
  .agents/plugins/marketplace.json
  plugins/kataza-code-skill/
  config-samples/{config-base.toml,code.config.toml}
```

From that directory:

```bash
codex plugin marketplace add .
codex plugin marketplace list
codex plugin add kataza-code-skill@kataza-local
```

If `codex plugin add` is unavailable in your installed Codex CLI, use the supported local-plugin installation controls in your Codex desktop app or update Codex. `marketplace add` registers a source; it does not always install the plugin by itself.

## Alternative: plugin ZIP only

Unpack `kataza-code-skill-v0.3.3.zip`, then copy its `kataza-code-skill/` folder into a local marketplace at `plugins/kataza-code-skill/`. Put `examples/marketplace.json` at the **marketplace root's** `.agents/plugins/marketplace.json` (not inside the plugin). The `source.path` is relative to the marketplace root and should be `./plugins/kataza-code-skill`.

## Main plugin

Official Matt Pocock install commands (run separately):

```bash
codex plugin marketplace add mattpocock/skills
codex plugin add mattpocock-skills@mattpocock
```

Matt's `domain-modeling` model-invoked Skill owns glossary/ADR updates. Kataza supplies a *transfer proposal*. Do not copy Matt source into Kataza or install a duplicate via `npx skills` unless deliberate.

## Enable only in `code` profile

Merge `config-samples/config-base.toml` into `~/.codex/config.toml` and `config-samples/code.config.toml` into `~/.codex/code.config.toml`. See `code-profile-only.md` for priority caveats. Launch:

```bash
codex --profile code
```

Call `$kataza-code-skill:clarify-the-implementation-flow` explicitly; Matt calls are `$mattpocock-skills:domain-modeling` when loaded through the official plugin or `$domain-modeling` when installed standalone.

## Renaming from v0.3.0

The old ID `kataza-codex-dev@kataza-local` is **not automatically renamed** by Codex. Disable the old entry in your config, update/reinstall the marketplace and remove the old copy if no longer wanted. Do not delete unrelated marketplace entries or overwrite `config.toml`. New ID is `kataza-code-skill@kataza-local`.

## Validation

```bash
cd plugins/kataza-code-skill
python3 scripts/validate_plugin.py
python3 -m unittest discover -s tests -v
```

All static checks can run without Codex installed. Real Codex loading/profile isolation and Matt cross-plugin invocation must be verified in your local environment and are not proven by these tests.

## Project-specific materials (not a Codex profile setting)

Copy `examples/project/.kataza-code.toml` to the root of each project that needs persisted implementation research, then choose `workspace.materials_parent` for that project. A one-off explicit path in a user request overrides it for that task. The plugin must **not** use a shared `~/.codex/code/data/implementation-work` or `$CODEX_HOME/kataza-implementation-work` fallback. When no parent is declared, use chat-only working notes and ask for a destination before saving/downloading. See `references/working-artifacts.md`.


## Initialize one project (new in v0.3.3)

Start Codex with the `code` profile in your target repository, and explicitly invoke:

```text
$kataza-code-skill:setup-kataza-code-skill
```

The setup skill uses a read-only discovery step, proposes the project-owned `workspace.materials_parent`, asks for confirmation, then creates a single `.kataza-code.toml` and optionally its materials parent. It never writes Matt Pocock's configuration, Domain or ADR files. See `docs/project-setup.md`.
