---
name: setup-kataza-code-skill
description: Explicit, once-per-project setup for Kataza Code Skill. Inspect the repository, help the user select where implementation working materials belong, and safely create the per-project .kataza-code.toml configuration. Never set up Matt's domain docs on the user's behalf.
---

# Setup Kataza Code Skill for this project

**Run once per repository, or rerun to inspect configuration.** This is a **user-invoked, prompt-driven** configuration workflow, analogous in spirit to Matt Pocock's `setup-matt-pocock-skills` but **independent** of Matt's issue-tracker and domain configuration. Never trigger it implicitly during coding tasks.

## 1. Explore, read-only

1. Resolve the **active project root** from the current working directory and repository layout (`git rev-parse --show-toplevel` if applicable, otherwise the user-designated project directory). Check `AGENTS.md` and project-specific instructions; do not edit them.
2. Inspect root `.kataza-code.toml`, if present, and any existing implementation materials folders. Confirm whether `workspace.materials_parent` already resolves to a valid path.
3. Inspect `docs/agents/domain.md`, `docs/agents/issue-tracker.md`, `CONTEXT.md` / `GLOSSARY.md`, `docs/adr/` **only to avoid collisions**. Do not infer that Matt is absent solely because these files are missing.
4. Execute `scripts/setup_project.py --repo <project-root>` from **this plugin's installed root** for an authoritative no-write check, or inspect the same files manually when Python 3.11 is unavailable. Never guess the plugin installation path.

## 2. Propose the project-owned materials parent

- Recommend reusing a clearly established local materials directory if it exists; otherwise present a reasonable example such as `./research-materials` **as a suggestion only**, never silently choose it.
- The user may choose **any approved dedicated directory** within or outside the project, including an absolute path. Relative paths resolve from the project root.
- State the resolved absolute path, whether it lies inside the repository, what already exists there, and whether the materials should be tracked by Git. Note that source snapshots may be large or contain third-party licenses.
- Explain that `workspace.materials_parent` specifies only the **parent**, not task folders; each task later uses `<materials_parent>/<task-slug>/` as needed.
- If no parent was given and none was previously configured, ask **one direct question**: *"这个项目的复杂实现资料要保存在哪个父目录？例如 `./research-materials`，也可以给绝对路径。"*
- Do **not** initialize merely because the setup skill was mentioned. Present an exact file-and-directory preview and obtain approval before any write.

## 3. Apply the minimal setup, only after confirmation

The canonical persisted configuration is **one** repository-root file:

```toml
# <repo>/.kataza-code.toml
[workspace]
materials_parent = "./research-materials"
```

After the user confirms, run from the installed plugin root:

```bash
python3 scripts/setup_project.py --repo /path/to/project \
  --parent './research-materials' --apply --create-parent
```

- `--apply` is the only write mode. Omit `--create-parent` if the user prefers to defer directory creation; no task subdirectories are created during setup.
- For a **user-approved external** parent path, add `--allow-external` to the apply command. Never infer approval merely because the path was printed.
- The script **never overwrites** an existing `.kataza-code.toml`. On reruns with an identical path it is idempotent; if changing an existing parent, show a diff and ask for explicit approval to edit the project file manually while preserving unrelated configuration.
- A missing parent path without approval is not an excuse to use `$CODEX_HOME`, `/tmp`, the plugin installation directory, or a hidden global default.
- Do not automatically edit `.gitignore`. When materials are inside the repository, recommend a targeted ignore rule only if the user wants them untracked; ask before writing it.

## 4. Verify and report

1. Re-run `scripts/setup_project.py --repo /path/to/project` (read-only) and check that config points to the approved directory.
2. Report the project root, exact config file, resolved materials parent, whether the directory was created or already existed, and any warning about Git tracking or external files.
3. Show the next available Skills: `$kataza-code-skill:clarify-the-implementation-flow`, `$kataza-code-skill:search-for-implementation`, `$kataza-code-skill:code-with-information`, and `$kataza-code-skill:implementation-handoff`.
4. If Matt's own setup is needed, **recommend** `$mattpocock-skills:setup-matt-pocock-skills` (or its actual installed name). **Do not invoke it, run Matt's domain-modeling, or modify Matt-managed files as part of Kataza setup.**

## Never do

- Never write to `AGENTS.md`, `CLAUDE.md`, `docs/agents/`, `CONTEXT.md`, `GLOSSARY.md`, `docs/adr/`, or any Matt-owned file.
- Never generate speculative implementation plans, `flow.md`, source downloads, task folders, decision candidates, Domain/ADR documents, or example code during setup.
- Never claim Codex was configured globally or a plugin installed merely because the project configuration was created. `code` profile installation is a separate responsibility.

See `references/working-artifacts.md` for project-scoped storage semantics and `docs/project-setup.md` for examples.
