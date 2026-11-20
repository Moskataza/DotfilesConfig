# Codex `code` profile-only activation

There are **two independent gates**:

1. All nine `skills/*/agents/openai.yaml` declare `policy.products: [CODEX]` and `policy.allow_implicit_invocation: false`. This limits the skills to Codex and requires explicit invocation.
2. Installed plugin ID `kataza-code-skill@kataza-local` is disabled in the base user configuration and enabled only in the `code` profile. A profile is NOT automatically inferred by a Skill.

## Base settings: ~/.codex/config.toml

**Merge**, don't replace your existing file, with:

```toml
[plugins."kataza-code-skill@kataza-local"]
enabled = false
```

## Code profile: ~/.codex/code.config.toml

```toml
[plugins."kataza-code-skill@kataza-local"]
enabled = true
```

Launch `codex --profile code`; default launch `codex` should remain disabled. For another profile, leave the plugin disabled or explicitly set `false` in its profile file. **Important:** a trusted project's `.codex/config.toml` has higher precedence than your profile, so remove any contradictory enablement from repo-level config. Other installations, direct standalone copies of these skills, or administrative policies may still expose them outside this plugin; do not install duplicates.

With the official Matt plugin installed, it can remain enabled outside `code` as the main engineering toolkit. Only Kataza is gated by this profile. If you also have the old `kataza-codex-dev@kataza-local` installed, disable its old ID to avoid duplicate Skills.

## Namespaced invocation

```text
$kataza-code-skill:clarify-the-implementation-flow
$kataza-code-skill:search-for-implementation
$kataza-code-skill:code-with-information
$kataza-code-skill:implementation-handoff
```

The user controls transitions between the first three explicit stages; Codex should not claim these user-invoked stages were automatically chained. After completion, Matt's *model-invoked* domain-modeling may be engaged if present, or a ready-to-send payload is returned.

See https://developers.openai.com/zh-Hans/docs/config-file/config-basic for configuration precedence.

## Profile != material storage location

`--profile code` controls plugin loading only. It **does not** choose a project materials parent. Do not set a global `KATAZA_IMPLEMENTATION_WORKDIR` in a `codex-code` launcher. Each repository chooses its own location via `.kataza-code.toml` or the current user's explicit direction; see `../references/working-artifacts.md`.
