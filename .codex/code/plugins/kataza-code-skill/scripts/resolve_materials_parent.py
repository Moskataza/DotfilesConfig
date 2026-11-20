#!/usr/bin/env python3
"""Resolve a project-chosen implementation materials directory; never default to global CODEX_HOME.

Python >=3.11. This helper reads `.kataza-code.toml` without altering it.
"""

from __future__ import annotations

import argparse
from pathlib import Path
import re
import sys
import tomllib

CONFIG_NAME = '.kataza-code.toml'
TASK_SLUG = re.compile(r'[a-zA-Z0-9][a-zA-Z0-9._-]*\Z')


def resolve_materials_path(repo: Path, task: str, explicit_parent: str | None = None) -> Path:
    repo = repo.expanduser().resolve(strict=True)
    if not repo.is_dir():
        raise ValueError(f'Not a repository directory: {repo}')
    if not TASK_SLUG.fullmatch(task) or task in ('.', '..'):
        raise ValueError('Task must be a single safe directory name (letters, digits, dot, dash, underscore)')

    if explicit_parent is not None:
        raw = explicit_parent
    else:
        config = repo / CONFIG_NAME
        if not config.is_file():
            raise ValueError(
                'No materials parent specified. Set [workspace] materials_parent in '
                f'{config}, or supply --parent. No global fallback is used.'
            )
        try:
            settings = tomllib.loads(config.read_text(encoding='utf-8'))
        except (tomllib.TOMLDecodeError, UnicodeError) as exc:
            raise ValueError(f'Invalid project config {config}: {exc}') from exc
        workspace = settings.get('workspace')
        raw = workspace.get('materials_parent') if isinstance(workspace, dict) else None

    if not isinstance(raw, str) or not raw.strip():
        raise ValueError('materials_parent must be a nonempty path string')
    parent = Path(raw.strip()).expanduser()
    if not parent.is_absolute():
        parent = repo / parent
    return (parent / task).resolve(strict=False)


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', default='.', help='Repository root (defaults to current directory)')
    parser.add_argument('--task', required=True, help='One task slug (single directory component)')
    parser.add_argument('--parent', help='Explicit per-task materials parent; overrides project config')
    parser.add_argument('--create', action='store_true', help='Create the resolved task directory')
    args = parser.parse_args(argv)
    try:
        directory = resolve_materials_path(Path(args.repo), args.task, args.parent)
        if args.create:
            directory.mkdir(parents=True, exist_ok=True)
    except (ValueError, OSError) as exc:
        print(f'ERROR: {exc}', file=sys.stderr)
        return 2
    print(directory)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
