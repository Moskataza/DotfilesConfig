"""Tests for per-project materials path resolution, with no global fallback."""
from pathlib import Path
import importlib.util
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT/'scripts/resolve_materials_parent.py'
spec = importlib.util.spec_from_file_location('resolve_materials_parent', SCRIPT)
resolver = importlib.util.module_from_spec(spec)
spec.loader.exec_module(resolver)


class ProjectMaterialsTests(unittest.TestCase):
    def test_relative_path_resolved_from_repo_root(self):
        with tempfile.TemporaryDirectory() as d:
            repo=Path(d)
            (repo/'.kataza-code.toml').write_text('[workspace]\nmaterials_parent = "./docs/working"\n')
            expected=repo/'docs/working/task-one'
            self.assertEqual(resolver.resolve_materials_path(repo,'task-one'), expected)
            self.assertFalse(expected.exists(), 'Resolver must not create the directory')

    def test_absolute_parent_outside_repo(self):
        with tempfile.TemporaryDirectory() as d:
            repo=Path(d)/'repo'; repo.mkdir()
            out=Path(d)/'shared/mine'
            (repo/'.kataza-code.toml').write_text(f'[workspace]\nmaterials_parent = "{out}"\n')
            self.assertEqual(resolver.resolve_materials_path(repo,'foo'),out/'foo')

    def test_one_off_explicit_parent_overrides_project_config(self):
        with tempfile.TemporaryDirectory() as d:
            repo=Path(d)
            conf=repo/'.kataza-code.toml'; conf.write_text('[workspace]\nmaterials_parent = "./configured"\n')
            expected=repo/'one-off/bar'
            self.assertEqual(resolver.resolve_materials_path(repo,'bar','./one-off'),expected)
            self.assertIn('./configured',conf.read_text(),'Override must not rewrite project config')

    def test_no_config_means_no_global_fallback(self):
        with tempfile.TemporaryDirectory() as d:
            with self.assertRaisesRegex(ValueError,'No materials parent specified'):
                resolver.resolve_materials_path(Path(d),'task')
            cmd=subprocess.run([sys.executable,str(SCRIPT),'--repo',d,'--task','task'],capture_output=True,text=True)
            self.assertEqual(cmd.returncode,2)
            self.assertIn('No global fallback',cmd.stderr)

    def test_reject_unsafe_task_components_and_nonstring_parent(self):
        with tempfile.TemporaryDirectory() as d:
            repo=Path(d)
            (repo/'.kataza-code.toml').write_text('[workspace]\nmaterials_parent = 7\n')
            with self.assertRaisesRegex(ValueError,'nonempty path string'):
                resolver.resolve_materials_path(repo,'task')
            for name in ('../bad','x/y','.', '..'):
                with self.subTest(name=name), self.assertRaisesRegex(ValueError,'single safe directory name'):
                    resolver.resolve_materials_path(repo,name,'./parent')

    def test_create_is_opt_in(self):
        with tempfile.TemporaryDirectory() as d:
            repo=Path(d)
            (repo/'.kataza-code.toml').write_text('[workspace]\nmaterials_parent = "./created"\n')
            a=subprocess.run([sys.executable,str(SCRIPT),'--repo',d,'--task','task'],capture_output=True,text=True)
            self.assertEqual(a.returncode,0,a.stderr)
            dest=repo/'created/task'
            self.assertFalse(dest.exists())
            b=subprocess.run([sys.executable,str(SCRIPT),'--repo',d,'--task','task','--create'],capture_output=True,text=True)
            self.assertEqual(b.returncode,0,b.stderr)
            self.assertTrue(dest.is_dir())


if __name__=='__main__':
    unittest.main()
