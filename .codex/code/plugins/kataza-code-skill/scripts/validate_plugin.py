#!/usr/bin/env python3
"""Validate kataza-code-skill structure and key contracts (stdlib only).

Run inside the plugin directory: python3 scripts/validate_plugin.py
Checks file structure/identifiers, not actual installed Codex runtime behavior.
"""
from __future__ import annotations

import json
from pathlib import Path
import re
import sys
import tomllib

ROOT = Path(__file__).resolve().parents[1]
EXPECTED_NAME = 'kataza-code-skill'
EXPECTED_VERSION = '0.3.3'
EXPECTED_SKILLS = {
    'setup-kataza-code-skill',
    'clarify-the-implementation-flow',
    'search-for-implementation',
    'code-with-information',
    'implementation-handoff',
    'go-backend',
    'ml-experiment',
    'research-code',
    'container-stack',
}
errors: list[str] = []


def check(ok: bool, message: str) -> None:
    if not ok:
        errors.append(message)


def parse_frontmatter(text: str, where: str) -> dict[str, str]:
    match = re.match(r'\A---\r?\n(.*?)\r?\n---\r?\n', text, flags=re.DOTALL)
    if not match:
        errors.append(f'{where}: invalid/missing YAML frontmatter')
        return {}
    values = {}
    for ln in match.group(1).splitlines():
        if re.match(r'^\w[\w-]*:\s*', ln):
            key, _, val = ln.partition(':')
            values[key] = val.strip().strip('"\'')
    return values


def load_json(rel: str) -> dict:
    file = ROOT / rel
    check(file.is_file(), f'missing {rel}')
    try:
        return json.loads(file.read_text('utf-8'))
    except (FileNotFoundError, ValueError) as exc:
        errors.append(f'bad JSON in {rel}: {exc}')
        return {}


canon = load_json('.codex-plugin/plugin.json')
portable = load_json('plugin.json')
for label, data in (('Codex', canon), ('Portable', portable)):
    check(data.get('name') == EXPECTED_NAME, f'{label}: plugin name mismatch')
    check(data.get('version') == EXPECTED_VERSION, f'{label}: version mismatch')
    check(data.get('skills') == './skills/', f'{label}: missing or unsafe skills directory')
    check(bool(data.get('description')), f'{label}: missing description')
    check(data.get('interface', {}).get('displayName') == 'Kataza Code Skill', f'{label}: wrong display name')
    check('onboardingSkill' not in data, f'{label}: setup stays an explicit Skill, not auto-onboarding')
    check('mcpServers' not in data and 'hooks' not in data, f'{label}: unexpected MCP or hook')
check((ROOT / 'README.md').is_file(), 'README missing')

actual = {x.name for x in (ROOT / 'skills').iterdir() if x.is_dir()}
check(actual == EXPECTED_SKILLS, f'Skill inventory mismatch: missing={EXPECTED_SKILLS - actual}; unexpected={actual - EXPECTED_SKILLS}')
display_names: set[str] = set()
for skill in sorted(actual):
    f = ROOT / 'skills' / skill / 'SKILL.md'
    a = ROOT / 'skills' / skill / 'agents' / 'openai.yaml'
    check(f.is_file(), f'missing {f.relative_to(ROOT)}')
    check(a.is_file(), f'missing {a.relative_to(ROOT)}')
    if not f.is_file() or not a.is_file():
        continue
    body = f.read_text('utf-8')
    fm = parse_frontmatter(body, str(f.relative_to(ROOT)))
    check(fm.get('name') == skill, f'{skill}: frontmatter name must equal folder')
    check(0 < len(fm.get('description', '')) <= 1024, f'{skill}: empty/long description')
    check(len(f'{EXPECTED_NAME}:{skill}') <= 64, f'{skill}: namespaced identity too long')
    am = a.read_text('utf-8')
    match = re.search(r'^\s*display_name:\s*["\']?(.+?)["\']?\s*$', am, flags=re.M)
    dname = match.group(1).strip('"\' ') if match else ''
    check(bool(dname), f'{skill}: display_name missing')
    check(dname not in display_names, f'{skill}: repeated display name')
    display_names.add(dname)
    check('short_description:' in am and 'default_prompt:' in am, f'{skill}: missing interface text')
    check('products:' in am and re.search(r'^\s*-\s*CODEX\s*$', am, flags=re.M) is not None, f'{skill}: CODEX-only policy missing')
    check(re.search(r'^\s*allow_implicit_invocation:\s*false\s*$', am, flags=re.M) is not None, f'{skill}: must disable implicit invocation')

market = load_json('marketplace.example.json')
check(market == load_json('examples/marketplace.json'), 'marketplace examples differ')
check(market.get('name') == 'kataza-local', 'marketplace name wrong')
entries = market.get('plugins', [])
check(len(entries) == 1, 'marketplace must contain exactly one Kataza entry')
if entries:
    entry = entries[0]
    check(entry.get('name') == EXPECTED_NAME, 'marketplace entry name mismatch')
    check(entry.get('source') == {'source': 'local', 'path': './plugins/kataza-code-skill'}, 'marketplace local source mismatch')
    check(entry.get('policy', {}).get('installation') == 'AVAILABLE', 'marketplace installation policy mismatch')
    check(entry.get('policy', {}).get('authentication') == 'ON_INSTALL', 'marketplace auth policy mismatch')
    check(bool(entry.get('category')), 'marketplace category missing')

base_path = ROOT / 'examples' / 'config-base.toml'
code_path = ROOT / 'examples' / 'code.config.toml'
try:
    base = tomllib.loads(base_path.read_text('utf-8'))
    code = tomllib.loads(code_path.read_text('utf-8'))
    key = 'kataza-code-skill@kataza-local'
    check(base.get('plugins', {}).get(key, {}).get('enabled') is False, 'plugin must be disabled by default')
    check(code.get('plugins', {}).get(key, {}).get('enabled') is True, 'plugin must be enabled in code profile')
except (OSError, ValueError) as exc:
    errors.append(f'invalid profile examples: {exc}')

for name in ('clarify-the-implementation-flow', 'search-for-implementation', 'code-with-information'):
    doc = (ROOT / 'skills' / name / 'SKILL.md').read_text('utf-8')
    check('docs/adr/' in doc, f'{name}: missing documentation boundary')
    check(('Do not' in doc or '**Do not**' in doc), f'{name}: missing persistence guard')

setup = (ROOT / 'skills/setup-kataza-code-skill/SKILL.md').read_text('utf-8')
for phrase in ('--apply', '--create-parent', '.kataza-code.toml', 'Matt', 'Never'):
    check(phrase in setup, f'setup skill missing {phrase}')
check((ROOT / 'scripts/setup_project.py').is_file(), 'setup helper missing')
check((ROOT / 'docs/project-setup.md').is_file(), 'project setup guide missing')

handoff = (ROOT / 'skills/implementation-handoff/SKILL.md').read_text('utf-8')
check('domain-modeling' in handoff, 'handoff must target Matt domain-modeling')
check('No durable knowledge updates warranted' in handoff, 'handoff must handle zero candidate case')
check('never writes' in handoff.lower(), 'handoff must disallow direct domain writes')
check('hard to reverse' in handoff.lower() and 'surprising without context' in handoff.lower() and 'genuine' in handoff.lower(), 'handoff missing Matt 3-criterion gate')

if errors:
    print(f'Validation failed: {len(errors)} issue(s):')
    for error in errors:
        print(' -', error)
    sys.exit(1)
print(f'Validation passed: {len(actual)} Codex-only explicit skills, matched manifests, local marketplace, and profile split.')
