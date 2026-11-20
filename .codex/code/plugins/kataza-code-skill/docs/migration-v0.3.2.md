# Upgrade from v0.3.2 to v0.3.3

- Added the ninth explicit Codex Skill: `$kataza-code-skill:setup-kataza-code-skill`.
- Added `scripts/setup_project.py`: inspection by default, opt-in `--apply`, idempotent first-time project configuration.
- Added `docs/project-setup.md` and setup tests.
- Other eight Skills and `scripts/resolve_materials_parent.py` retain their invocation and storage contracts.
- No migration is required for existing per-project `.kataza-code.toml` files. Rerun setup to inspect; it does not overwrite previous choices.
- The plugin still must be explicitly enabled under `code` profile; project setup is not plugin installation.
- No domain or Matt-managed files are modified by setup.
