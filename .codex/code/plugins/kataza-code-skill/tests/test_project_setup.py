"""Tests for explicit, safe and idempotent Kataza per-project setup."""

from pathlib import Path
import importlib.util
import json
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/setup_project.py"
spec = importlib.util.spec_from_file_location("kataza_setup_project", SCRIPT)
setup_module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(setup_module)


class SetupProjectTests(unittest.TestCase):
    def run_setup(self, repo: Path, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, str(SCRIPT), "--repo", str(repo), *args],
            text=True, capture_output=True,
        )

    def test_inspection_never_writes(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            result = self.run_setup(repo, "--parent", "./research-materials")
            self.assertEqual(result.returncode, 0, result.stderr)
            data = json.loads(result.stdout)
            self.assertEqual(data["mode"], "inspect")
            self.assertEqual(data["config_status"], "missing")
            self.assertFalse((repo / ".kataza-code.toml").exists())
            self.assertFalse((repo / "research-materials").exists())

    def test_explicit_init_only_creates_config_and_parent(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            (repo / "AGENTS.md").write_text("original agent policy\n")
            (repo / "docs/agents").mkdir(parents=True)
            (repo / "docs/agents/domain.md").write_text("Matt domain config\n")
            result = self.run_setup(repo, "--parent", "./research-materials", "--apply", "--create-parent")
            self.assertEqual(result.returncode, 0, result.stderr)
            config = (repo / ".kataza-code.toml").read_text()
            self.assertIn('materials_parent = "./research-materials"', config)
            self.assertEqual((repo / "AGENTS.md").read_text(), "original agent policy\n")
            self.assertEqual((repo / "docs/agents/domain.md").read_text(), "Matt domain config\n")
            self.assertEqual([p.name for p in (repo / "research-materials").iterdir()], [])

    def test_existing_config_idempotent_without_overwrite(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            path = repo / ".kataza-code.toml"
            original = "# personally edited\n[workspace]\nmaterials_parent = './my-notes'\n[extra]\nkeep = 123\n"
            path.write_text(original)
            first = self.run_setup(repo, "--parent", "./my-notes", "--apply", "--create-parent")
            self.assertEqual(first.returncode, 0, first.stderr)
            second = self.run_setup(repo, "--apply")
            self.assertEqual(second.returncode, 0, second.stderr)
            self.assertEqual(path.read_text(), original)
            self.assertFalse(json.loads(second.stdout)["changed"])
            self.assertTrue((repo / "my-notes").is_dir())

    def test_mismatched_parent_never_overwritten(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            path = repo / ".kataza-code.toml"
            path.write_text('[workspace]\nmaterials_parent = "./mine"\n')
            result = self.run_setup(repo, "--parent", "./other", "--apply")
            self.assertEqual(result.returncode, 2)
            self.assertIn("will not overwrite", result.stderr.lower())
            self.assertFalse((repo / "other").exists())
            self.assertIn("mine", path.read_text())

    def test_external_requires_extra_confirmation(self):
        with tempfile.TemporaryDirectory() as d:
            base = Path(d)
            repo = base / "repo"
            repo.mkdir()
            external = base / "external-notes"
            denied = self.run_setup(repo, "--parent", str(external), "--apply", "--create-parent")
            self.assertEqual(denied.returncode, 2)
            self.assertFalse((repo / ".kataza-code.toml").exists())
            allowed = self.run_setup(repo, "--parent", str(external), "--apply", "--create-parent", "--allow-external")
            self.assertEqual(allowed.returncode, 0, allowed.stderr)
            self.assertTrue(external.is_dir())
            self.assertTrue((repo / ".kataza-code.toml").is_file())

    def test_apply_without_selected_parent_fails(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            result = self.run_setup(repo, "--apply")
            self.assertEqual(result.returncode, 2)
            self.assertIn("No materials parent selected", result.stderr)
            self.assertFalse((repo / ".kataza-code.toml").exists())

    def test_parent_creation_is_explicit(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            pre = self.run_setup(repo, "--parent", "./materials", "--create-parent")
            self.assertEqual(pre.returncode, 2)
            self.assertFalse((repo / "materials").exists())
            applied = self.run_setup(repo, "--parent", "./materials", "--apply")
            self.assertEqual(applied.returncode, 0, applied.stderr)
            self.assertFalse((repo / "materials").exists())

    def test_reject_root_git_and_global_codex(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            for raw in (".", "..", "/", "./.git/references", "./.codex/work", str(Path.home()/".codex"/"global")):
                with self.subTest(path=raw):
                    result = self.run_setup(repo, "--parent", raw, "--apply")
                    self.assertEqual(result.returncode, 2, (raw, result.stdout))
                    self.assertFalse((repo / ".kataza-code.toml").exists())

    def test_damaged_config_is_not_overwritten(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            config = repo / ".kataza-code.toml"
            config.write_text("[workspace\nnope = 1\n")
            result = self.run_setup(repo, "--parent", "./materials", "--apply")
            self.assertEqual(result.returncode, 2)
            self.assertEqual(config.read_text(), "[workspace\nnope = 1\n")

    def test_non_ascii_parent_roundtrip(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            result = self.run_setup(repo, "--parent", "./研发资料", "--apply", "--create-parent")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertTrue((repo / "研发资料").is_dir())
            again = self.run_setup(repo)
            self.assertEqual(again.returncode, 0, again.stderr)
            self.assertEqual(json.loads(again.stdout)["materials_parent"], str(repo / "研发资料"))

    def test_no_matt_configuration_changes(self):
        with tempfile.TemporaryDirectory() as d:
            repo = Path(d)
            (repo / "docs/agents").mkdir(parents=True)
            (repo / "docs/agents/issue-tracker.md").write_text("original\n")
            (repo / "CONTEXT.md").write_text("Domain\n")
            result = self.run_setup(repo, "--parent", "./notes", "--apply", "--create-parent")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual((repo / "CONTEXT.md").read_text(), "Domain\n")
            self.assertEqual((repo / "docs/agents/issue-tracker.md").read_text(), "original\n")
            self.assertFalse((repo / "docs/adr").exists())


if __name__ == "__main__":
    unittest.main()
