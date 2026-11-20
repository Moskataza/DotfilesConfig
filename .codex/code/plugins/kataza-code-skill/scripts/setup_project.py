#!/usr/bin/env python3
"""Inspect or initialize Kataza project-scoped implementation materials.

Python >=3.11, stdlib only. By default inspect/preview; --apply is the
only write mode. Never touches AGENTS.md, Matt Pocock docs or domain docs.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys
import tomllib

CONFIG_NAME = ".kataza-code.toml"


def project_root(repo: str | Path) -> Path:
    root = Path(repo).expanduser().resolve(strict=True)
    if not root.is_dir():
        raise ValueError(f"Project root is not a directory: {root}")
    return root


def parent_path(root: Path, raw: str) -> Path:
    if not isinstance(raw, str) or not raw.strip():
        raise ValueError("materials_parent must be a nonempty path string")
    if "\x00" in raw or raw.strip() in (".", ".."):
        raise ValueError("Choose a dedicated materials parent, not the project root")
    # Do not silently interpret environment variable names as path syntax.
    if "$" in raw:
        raise ValueError("Use an absolute path or a relative path; do not use shell variables")
    target = Path(raw.strip()).expanduser()
    if not target.is_absolute():
        target = root / target
    target = target.resolve(strict=False)
    home = Path.home().resolve()
    if target in (Path("/"), home, root):
        raise ValueError("materials_parent must be a dedicated subdirectory, not /, HOME or the project root")
    if target == (home / ".codex") or (home / ".codex") in target.parents:
        raise ValueError("Project materials must not be stored inside global ~/.codex")
    try:
        relative = target.relative_to(root)
    except ValueError:
        relative = None
    if relative and (relative.parts[0] in (".git", ".codex")):
        raise ValueError("Project materials must not be stored in .git/ or .codex/")
    return target


def existing_parent(root: Path) -> tuple[str | None, Path | None]:
    config = root / CONFIG_NAME
    if not config.exists():
        return None, None
    if not config.is_file():
        raise ValueError(f"Configuration is not a regular file: {config}")
    try:
        settings = tomllib.loads(config.read_text(encoding="utf-8"))
    except (tomllib.TOMLDecodeError, UnicodeError) as exc:
        raise ValueError(f"Cannot parse existing config; refusing to overwrite: {exc}") from exc
    section = settings.get("workspace")
    raw = section.get("materials_parent") if isinstance(section, dict) else None
    if not isinstance(raw, str) or not raw.strip():
        raise ValueError(f"Existing {CONFIG_NAME} lacks workspace.materials_parent; edit it manually")
    return raw, parent_path(root, raw)


def matt_status(root: Path) -> list[str]:
    paths = (
        "AGENTS.md",
        "CLAUDE.md",
        "docs/agents/domain.md",
        "docs/agents/issue-tracker.md",
        "docs/adr",
        "CONTEXT.md",
        "GLOSSARY.md",
    )
    return [item for item in paths if (root / item).exists()]


def render_config(raw: str) -> str:
    # TOML quoted string uses JSON-compatible escapes for ordinary UTF-8 paths.
    return (
        "# Project-local setup for kataza-code-skill.\n"
        "# This is an implementation WORKSPACE, not a domain or ADR store.\n"
        "# Relative paths are resolved from the project root.\n"
        "[workspace]\n"
        f"materials_parent = {json.dumps(raw, ensure_ascii=False)}\n"
    )


def setup(root: Path, parent: str | None, *, apply: bool = False,
          create_parent: bool = False, allow_external: bool = False) -> dict:
    if create_parent and not apply:
        raise ValueError("--create-parent requires --apply")
    original_raw, saved = existing_parent(root)
    requested = parent_path(root, parent) if parent is not None else None
    if saved is not None and requested is not None and saved != requested:
        raise ValueError(
            f"Config already specifies {saved}; requested {requested}. "
            "Setup will not overwrite an existing config. Review and edit .kataza-code.toml manually."
        )
    chosen = requested if requested is not None else saved
    if chosen is None and apply:
        raise ValueError("No materials parent selected. Pass --parent after confirming with the user")
    outside = chosen is not None and not chosen.is_relative_to(root)
    if apply and outside and not allow_external:
        raise ValueError("External materials parent requires --allow-external after user confirmation")
    if chosen is not None and chosen.exists() and not chosen.is_dir():
        raise ValueError(f"Materials destination exists but is not a directory: {chosen}")
    created = False
    parent_existed = bool(chosen and chosen.is_dir())
    if apply:
        if create_parent and chosen is not None:
            chosen.mkdir(parents=True, exist_ok=True)
        if saved is None and parent is not None:
            config = root / CONFIG_NAME
            try:
                with config.open("x", encoding="utf-8") as file:
                    file.write(render_config(parent.strip()))
            except FileExistsError as exc:
                raise ValueError("Concurrent setup changed .kataza-code.toml; retry inspect") from exc
            created = True
    return {
        "repo": str(root),
        "config_file": str(root / CONFIG_NAME),
        "config_status": "created" if created else ("existing" if saved is not None else "missing"),
        "materials_parent": str(chosen) if chosen is not None else None,
        "outside_project": bool(outside),
        "materials_parent_exists": bool(chosen and chosen.is_dir()),
        "matt_files_detected": matt_status(root),
        "changed": bool(created or (apply and create_parent and not parent_existed)),
        "mode": "apply" if apply else "inspect",
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", default=".", help="Explicit project root (default: current directory)")
    parser.add_argument("--parent", help="Project-chosen materials parent (relative to project root or absolute)")
    parser.add_argument("--apply", action="store_true", help="Write new .kataza-code.toml, if missing")
    parser.add_argument("--create-parent", action="store_true", help="Create chosen materials parent (requires --apply)")
    parser.add_argument("--allow-external", action="store_true", help="Confirm external path already approved by user")
    args = parser.parse_args(argv)
    try:
        result = setup(
            project_root(args.repo), args.parent, apply=args.apply,
            create_parent=args.create_parent, allow_external=args.allow_external,
        )
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
