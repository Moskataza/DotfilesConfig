# Upgrade v0.3.1 → v0.3.2: project-scoped materials parent

- **Breaking behavior for materials:** removed the global `$CODEX_HOME/kataza-implementation-work` fallback and the prior `KATAZA_IMPLEMENTATION_WORKDIR` convention. `code` profile now only controls plugin availability; it does not imply a storage directory.
- Each project may set `[workspace] materials_parent = "..."` in `<repo>/.kataza-code.toml`. The user may override the parent for a single task in natural language or with `--parent` when running the path resolver helper.
- New read-only helper `scripts/resolve_materials_parent.py` verifies the destination; `--create` creates it intentionally, not by default.
- All implementation materials live under the specified `<materials-parent>/<task-slug>/` when needed. Code and tests remain in the repository, and Matt continues to own accepted Domain/ADR writes.
- Remove any global `KATAZA_IMPLEMENTATION_WORKDIR` export from `~/.zshrc` and old launchers; there is no automatic migration/deletion of existing materials. Move any existing data into the parent folder chosen for each project **only after reviewing its contents**.
- If no parent has been chosen, the agent should keep plans and links in the conversation, not silently write to some other location.
