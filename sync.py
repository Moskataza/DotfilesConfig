#!/usr/bin/env python3
"""Copy allowlisted home configuration into this repository, never the reverse."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parent
SECRET_KEY = re.compile(r"(?i)(?:^|[_-])(?:api[_-]?key|auth[_-]?token|access[_-]?token|refresh[_-]?token|token|secret|password|passwd|authorization)$")
SECRET_VALUE = re.compile(rb"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----|\b(?:sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})\b")

def scrub(value):
    if isinstance(value, dict):
        return {k: scrub(v) for k, v in value.items() if not SECRET_KEY.search(k)}
    if isinstance(value, list):
        return [scrub(v) for v in value]
    return value

def digest(data):
    return hashlib.sha256(data).hexdigest()

def destination(name):
    relative = Path(name)
    if relative.is_absolute() or ".." in relative.parts or not relative.parts:
        raise ValueError(f"Invalid relative path: {name}")
    target = ROOT / relative
    # Never follow a repository symlink back into active home configuration.
    for p in [target, *target.parents]:
        if p == ROOT:
            break
        if p.is_symlink():
            raise ValueError(f"Refusing repository symlink: {p}")
    return target

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--home", type=Path, default=Path.home())
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true", help="update repository copies")
    mode.add_argument("--check", action="store_true", help="exit 1 if copies differ")
    args = parser.parse_args()
    home = args.home.resolve()
    if home == ROOT or ROOT in home.parents:
        raise ValueError("Source home must be outside this repository")
    config = json.loads((ROOT / "sync-manifest.json").read_text())
    sources = {}
    missing = []
    skipped = []
    def include(p):
        name = p.relative_to(home).as_posix()
        if p.is_symlink():
            skipped.append(name)
        elif p.is_file():
            sources[name] = p
    for name in config["files"]:
        destination(name)
        p = home / name
        if p.exists() or p.is_symlink():
            include(p)
        else:
            missing.append(name)
    for name in config["directories"]:
        destination(name)
        base = home / name
        if base.is_symlink():
            skipped.append(name)
            continue
        if not base.exists():
            continue
        for root, dirs, files in os.walk(base, followlinks=False):
            for d in dirs:
                if (Path(root) / d).is_symlink():
                    skipped.append((Path(root) / d).relative_to(home).as_posix())
            dirs[:] = [d for d in dirs if d not in config["exclude_names"] and not (Path(root) / d).is_symlink()]
            for filename in files:
                if filename in config["exclude_names"] or any(filename.endswith(s) for s in config["exclude_suffixes"]):
                    continue
                include(Path(root) / filename)
    # Prepare and validate everything before writing any repository copy.
    prepared = {}
    originals = {}
    removed_fields = []
    for name, p in sorted(sources.items()):
        target = destination(name)
        raw = p.read_bytes()
        originals[name] = digest(raw)
        data = raw
        if name in config["sanitize_json"]:
            obj = json.loads(raw)
            clean = scrub(obj)
            if clean != obj:
                removed_fields.append(name)
                data = (json.dumps(clean, ensure_ascii=False, indent=2) + "\n").encode()
        if SECRET_VALUE.search(data):
            raise ValueError(f"Possible credential in {name}; inspect locally before syncing")
        prepared[name] = (target, data, p.stat().st_mode & 0o777)
    changes = [name for name, (target, data, _) in prepared.items()
               if not target.is_file() or target.read_bytes() != data]
    index = destination(".sync-index.json")
    index_data = (json.dumps({"files": sorted(prepared), "sanitized": removed_fields},
                             ensure_ascii=False, indent=2) + "\n").encode()
    if not index.is_file() or index.read_bytes() != index_data:
        changes.append(".sync-index.json")
    print(f"Selected {len(prepared)} files; {len(changes)} repository updates")
    for name in changes:
        print(f"UPDATE {name}")
    for name in removed_fields:
        print(f"SANITIZED credential fields: {name}")
    for name in missing:
        print(f"MISSING (existing repository copy retained): {name}")
    for name in skipped:
        print(f"SKIP symlink: {name}")
    if args.apply:
        for name, (target, data, permissions) in prepared.items():
            if name not in changes:
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
            target.chmod(permissions)
        if ".sync-index.json" in changes:
            index.write_bytes(index_data)
        for name, before in originals.items():
            if digest(sources[name].read_bytes()) != before:
                raise RuntimeError(f"Source changed during synchronization: {name}; retry")
        print("Repository updated; source configuration hashes unchanged.")
    elif not args.check:
        print("Preview only. Use --apply to update repository copies.")
    return 1 if args.check and changes else 0

if __name__ == "__main__":
    try:
        sys.exit(main())
    except (ValueError, OSError, RuntimeError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        sys.exit(2)
