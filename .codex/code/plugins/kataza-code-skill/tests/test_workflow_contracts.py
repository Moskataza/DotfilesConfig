"""Fast tests for the structural workflow contract; not an actual Codex integration run."""
from pathlib import Path
import json
import subprocess
import sys
import tomllib
import unittest

ROOT = Path(__file__).resolve().parents[1]
SETUP = ('setup-kataza-code-skill',)
CORE = ('clarify-the-implementation-flow','search-for-implementation','code-with-information','implementation-handoff')
SPECIALIZED = ('go-backend','ml-experiment','research-code','container-stack')

class WorkflowContracts(unittest.TestCase):
    def test_cli_validator(self):
        p = subprocess.run([sys.executable, str(ROOT/'scripts/validate_plugin.py')], cwd=ROOT, text=True, capture_output=True)
        self.assertEqual(p.returncode, 0, p.stdout+'\n'+p.stderr)

    def test_nine_explicit_skills_only(self):
        self.assertEqual({x.name for x in (ROOT/'skills').iterdir()}, set(SETUP+CORE+SPECIALIZED))

    def test_implementation_does_not_automatically_persist_domain_docs(self):
        for n in CORE[:3]:
            with self.subTest(name=n):
                s=(ROOT/'skills'/n/'SKILL.md').read_text()
                self.assertIn('docs/adr/',s)
                self.assertIn('Do not',s)
                self.assertNotIn('must write an ADR',s)

    def test_implementation_handoff_filters_then_delegates(self):
        s=(ROOT/'skills/implementation-handoff/SKILL.md').read_text().lower()
        for term in ('after complex code','domain-modeling','no durable knowledge updates warranted','hard to reverse','surprising without context','genuine','never writes','copyable prompt','actual final diff'):
            with self.subTest(term=term): self.assertIn(term,s)

    def test_matt_source_not_vendored(self):
        self.assertFalse((ROOT/'skills/domain-modeling').exists())
        self.assertFalse((ROOT/'skills/tdd').exists())
        self.assertFalse((ROOT/'skills/code-review').exists())
        self.assertFalse((ROOT/'skills/implement').exists())

    def test_profile_only_intent(self):
        base=tomllib.loads((ROOT/'examples/config-base.toml').read_text())
        code=tomllib.loads((ROOT/'examples/code.config.toml').read_text())
        key='kataza-code-skill@kataza-local'
        self.assertFalse(base['plugins'][key]['enabled'])
        self.assertTrue(code['plugins'][key]['enabled'])
        for n in SETUP+CORE+SPECIALIZED:
            a=(ROOT/'skills'/n/'agents/openai.yaml').read_text()
            self.assertIn('CODEX', a)
            self.assertIn('allow_implicit_invocation: false', a)

    def test_marketplace_name_and_source(self):
        j=json.loads((ROOT/'marketplace.example.json').read_text())
        self.assertEqual(j['name'],'kataza-local')
        self.assertEqual(j['plugins'][0]['name'],'kataza-code-skill')
        self.assertEqual(j['plugins'][0]['source'], {'source':'local','path':'./plugins/kataza-code-skill'})

    def test_project_owned_materials_and_no_global_default(self):
        ref=(ROOT/'references/working-artifacts.md').read_text()
        self.assertIn('.kataza-code.toml', ref)
        self.assertIn('materials_parent', ref)
        self.assertIn('Never silently fall back', ref)
        self.assertNotIn('${KATAZA_IMPLEMENTATION_WORKDIR:-', ref)
        for n in CORE:
            doc=(ROOT/'skills'/n/'SKILL.md').read_text()
            self.assertIn('references/working-artifacts.md', doc)

    def test_setup_is_separate_and_respects_matt_boundary(self):
        s=(ROOT/'skills/setup-kataza-code-skill/SKILL.md').read_text()
        for term in ('explicit', 'approval', '.kataza-code.toml', 'scripts/setup_project.py', 'Never write'):
            with self.subTest(term=term): self.assertIn(term, s)
        self.assertIn('allow_implicit_invocation: false',
                      (ROOT/'skills/setup-kataza-code-skill/agents/openai.yaml').read_text())

    def test_canonical_manifest_identity(self):
        a=json.loads((ROOT/'.codex-plugin/plugin.json').read_text())
        b=json.loads((ROOT/'plugin.json').read_text())
        for key in ('name','version','description','skills','interface'):
            self.assertEqual(a[key],b[key])
        self.assertEqual(a['name'],'kataza-code-skill')
        self.assertEqual(a['version'],'0.3.3')

if __name__=='__main__': unittest.main()
