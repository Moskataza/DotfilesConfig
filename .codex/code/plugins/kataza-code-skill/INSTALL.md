# Kataza Code Skill 0.3.1 — ready-to-register local marketplace

1. Extract this archive; `cd` into the extracted `kataza-code-skill-marketplace-v0.3.1/` directory.
2. Install Matt Pocock separately if desired: `codex plugin marketplace add mattpocock/skills` and `codex plugin add mattpocock-skills@mattpocock`.
3. Register this marketplace: `codex plugin marketplace add .`
4. Install this plugin: `codex plugin add kataza-code-skill@kataza-local` (check CLI support).
5. MERGE, never overwrite, `config-samples/config-base.toml` into `~/.codex/config.toml`, and `config-samples/code.config.toml` into `~/.codex/code.config.toml`.
6. Start `codex --profile code` and explicitly call `$kataza-code-skill:clarify-the-implementation-flow`.
7. For installation errors and migration details read `plugins/kataza-code-skill/docs/installation.md`.

Note: an existing project `.codex/config.toml` may override profile settings; don't put enabling entries there if strict isolation is desired. Disable the old `kataza-codex-dev@kataza-local` plugin separately if installed.
