# Upgrade v0.3.0 → kataza-code-skill 0.3.1

- **Renamed plugin identity:** `kataza-codex-dev` → `kataza-code-skill` (not an in-place update of the old plugin identifier).
- **Reduced footprint:** 16 → 8 Skills. Kept four complex-implementation methods and four stack-focused skills; removed setup, repo-explorer, codex-implementation, implement-feature, debug-fix, test-verify, code-review and ship-change because they overlap Matt Pocock or reintroduce a parallel orchestrator.
- **Canonical Codex entry:** `.codex-plugin/plugin.json`, synchronized with root portability `plugin.json`.
- **Manifest and marketplace:** aligned name, version and namespaced invocation; local source paths include `source: local`, policy and category.
- **Skill UI:** each `agents/openai.yaml` has a distinct display name and prompt; all eight remain Codex-only and explicit-invocation.
- **Decision transfer:** a minimal post-implementation proposal to Matt `domain-modeling`, not to Matt session `handoff` and not a separate ADR writer.
- **Profile:** base `config.toml` disables Kataza; `code.config.toml` enables it, with clear precedence caveats.
- **Tests:** structural, contract, manifest, example config and marketplace layout checks.

Old `kataza-codex-dev@kataza-local` activation remains separate. Explicitly disable/remove old ID before or after installing renamed plugin to avoid duplicate Skills.
