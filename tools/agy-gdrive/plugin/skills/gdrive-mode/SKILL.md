---
name: gdrive-mode
description: "Unified entry point and router for agy-gdrive. Automatically routes Google Drive, gemini-workspace, Voyager export, cross-account handoff, Skill packaging, and safe archive/delete tasks to the right leaf skill, CLI command, and principle so you never invoke them manually."
---

# GDrive Mode

Single entry point for `agy-gdrive`. The user states their intent in plain language; this skill routes to the right workflow, CLI command (`gdrive-lib`), and principle under `../<name>/SKILL.md` automatically.

## Non-Negotiables

- Read `~/tools/agy-gdrive/gdrive-lib/00_INDEX.md` before scanning directories or opening multiple files.
- Never bypass `gdrive-lib delete` with raw `rm`, `rclone delete`, or `rclone purge`.
- Never write into `~/.agy-profiles/matt`, `~/.gemini/config/`, or Voyager's own Google Drive backup folder.
- Keep `gemini-workspace` organized by **project/topic**, never by Google account.
- After changing workspace files or rules, refresh `00_INDEX.md` with `gdrive-lib index --write`.

## Intent Router

Match the user's request to the row below, load the named leaf skill (using `read_file` on `../<skill>/SKILL.md`), and run its workflow without asking the user to invoke the leaf skill by name.

| User Intent | Leaf Skill | Primary CLI Commands | Triggered Principles |
| :--- | :--- | :--- | :--- |
| Ask how `agy-gdrive` or Gemini Web works, why a rule exists, teach a workflow, or pick the right Local/Web tool | `gdrive-help` | Read-only (no mutations; inspect docs/config only) | — |
| Create, inspect, or switch playbooks for a long-horizon project | `gdrive-librarian` | `gdrive-lib project init <slug> ...`, `gdrive-lib project status`, `gdrive-lib project playbook <slug> --set <id>` | `principle-single-source-of-truth` |
| Sync local production codebase facts & curated `src/` (`code`/`writing`) to Drive | `gdrive-librarian` | `gdrive-lib project sync-repo <NN>_<slug> --from <repo-path> [--category code\|writing] [--include <path>]` | `principle-single-source-of-truth` |
| Configure or change directory ownership / read-write / sync permissions (plain language) | `gdrive-librarian` | `gdrive-lib autosync set-access <NN>_<slug> --path <subdir> --owner local\|web\|shared\|locked`, `gdrive-lib autosync policy <NN>_<slug>` | `principle-single-source-of-truth` |
| Configure or inspect automatic background sync (`sync-repo`, `copy-push`, `copy-pull`, `bisync`) | `gdrive-librarian` | `gdrive-lib autosync add ...`, `gdrive-lib autosync status`, `gdrive-lib autosync install`, `gdrive-lib autosync run` | `principle-single-source-of-truth` |
| Add a new Family account to a project (prevent self-review bias) | `gdrive-handoff` | `gdrive-lib project account <slug> --account <acc> --role reviewer\|auditor` | `principle-single-source-of-truth` |
| Enable or advance additive Mastery Mode for a specific project | `gdrive-librarian` | `gdrive-lib project mastery <slug> --enable \| --stage 1\|2\|3\|graduated \| --disable` | `principle-single-source-of-truth` |
| Switch Gemini accounts, hit quota, prepare or resume a handoff | `gdrive-handoff` | `gdrive-lib pack <slug>`, `gdrive-lib index --write` | `principle-single-source-of-truth` |
| Triage `02_inbox/`, file Voyager exports or web notes | `gdrive-librarian` | `gdrive-lib inbox --list`, `gdrive-lib inbox --file ...`, `gdrive-lib index --write` | `principle-append-before-merge`, `principle-single-source-of-truth` |
| Create or bundle a cross-account Web Skill (`<= 10` files, `<= 100 MB`) | `gdrive-skill-pack` | `gdrive-lib pack --skill <name>`, `gdrive-lib index --write` | `principle-single-source-of-truth` |
| Browse, search, read, copy, or link files anywhere in full `gdrive:` | `gdrive-librarian` | `gdrive-lib rc --scope gdrive <subcmd> ...` | — |
| Clean up, archive a project/file, or permanently delete files | `gdrive-librarian` | `gdrive-lib project archive <slug>`, `gdrive-lib archive <rel-path>` (default); `gdrive-lib delete ...` (dry-run first) | `principle-safe-archive-only` |
| Update shared rules, playbooks, or `WEB_SKILLS_SPEC` for web AI apps | `gdrive-librarian` | `gdrive-lib seed-rules --force`, `gdrive-lib index --write` | `principle-single-source-of-truth` |
| Diagnose mount, sync, or duplicate-filename issues | `gdrive-librarian` | `gdrive-lib doctor`, `gdrive-lib dedupe`, `gdrive-lib mount`, `gdrive-lib refresh` | `principle-append-before-merge` |

## Principles (Auto-Triggered)

Read the leaf file in full when its trigger applies:

- **Single Source of Truth** (`../principle-single-source-of-truth/SKILL.md`): Before editing `CONTEXT.md`, `00_INDEX.md`, or `00_RULES.*`.
- **Append Before Merge** (`../principle-append-before-merge/SKILL.md`): Before writing logs or triaging `02_inbox/` drops.
- **Safe Archive Only** (`../principle-safe-archive-only/SKILL.md`): Before any cleanup, archive, or permanent deletion.

## Autonomy vs. Pause Gate

- **Proceed without asking** on reversible operations: `mount`, `doctor`, `index --write`, `inbox --list`, unambiguous inbox filing, `pack`, `archive`, `dedupe` (dry-run), `seed-rules`, and read-only `rc --scope gdrive` commands (`ls`, `lsf`, `tree`, `cat`, `size`, `about`, `link`).
- **Always pause for explicit user confirmation** on irreversible or out-of-workspace writes:
  1. Permanent deletion: run `gdrive-lib delete [--scope ai-drive|gdrive] [--recursive] <rel-path>` (dry-run preview, exit 2), show the exact target path(s), and run `--confirm-delete` only after explicit approval.
  2. Duplicate mutation: run `gdrive-lib dedupe` (dry-run) first; pause before `gdrive-lib dedupe --apply`.
  3. Writes or moves outside `gemini-workspace` (`--scope gdrive copy/copyto/moveto/mkdir`).

## Output Contract

- Keep responses short and concrete.
- For any handoff or Skill pack, end with:
  1. Exact Google Drive path(s) to attach in the next account (using `.txt` mirrors when available).
  2. A copy-pasteable prompt for the incoming Gemini Web account.
  3. Verification that `00_INDEX.md` was refreshed.
