"""Behavior checks for one-way configuration synchronization."""
import contextlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location("dotfiles_sync", Path(__file__).parent / "sync.py")
sync = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sync)

class SyncTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.base = Path(self.temp.name)
        self.home = self.base / "home"
        self.repo = self.base / "repo"
        self.home.mkdir()
        self.repo.mkdir()
        self.config = {
            "files": [".zshrc", ".claude/settings.json"],
            "directories": [".custom"],
            "sanitize_json": [".claude/settings.json"],
            "exclude_names": [".git"],
            "exclude_suffixes": [":Zone.Identifier"]
        }
        (self.repo / "sync-manifest.json").write_text(json.dumps(self.config))
        (self.home / ".zshrc").write_bytes(b"export EDITOR=vim\r\n")
        (self.home / ".claude").mkdir()
        self.settings = {"env": {"ANTHROPIC_AUTH_TOKEN": "private-fixture-value",
                                  "ANTHROPIC_MODEL": "example"}, "theme": "dark"}
        (self.home / ".claude/settings.json").write_text(json.dumps(self.settings))

    def run_sync(self, *args):
        with patch.object(sync, "ROOT", self.repo), patch("sys.argv", [
                "sync.py", "--home", str(self.home), *args]), contextlib.redirect_stdout(io.StringIO()):
            return sync.main()

    def test_preview_and_check_do_not_write(self):
        self.assertEqual(self.run_sync(), 0)
        self.assertEqual(self.run_sync("--check"), 1)
        self.assertEqual(sorted(p.name for p in self.repo.iterdir()), ["sync-manifest.json"])

    def test_apply_preserves_source_and_is_idempotent(self):
        before = {p: p.read_bytes() for p in self.home.rglob("*") if p.is_file()}
        self.assertEqual(self.run_sync("--apply"), 0)
        self.assertEqual((self.repo / ".zshrc").read_bytes(), before[self.home / ".zshrc"])
        clean = json.loads((self.repo / ".claude/settings.json").read_text())
        self.assertEqual(clean, {"env": {"ANTHROPIC_MODEL": "example"}, "theme": "dark"})
        self.assertEqual(before, {p: p.read_bytes() for p in before})
        self.assertEqual(self.run_sync("--check"), 0)
        (self.home / ".zshrc").write_text("export EDITOR=nvim\n")
        self.assertEqual(self.run_sync("--check"), 1)

    def test_credential_detection_happens_before_writes(self):
        (self.home / ".custom").mkdir()
        (self.home / ".custom/key").write_text("sk-" + "x" * 30)
        with self.assertRaisesRegex(ValueError, "Possible credential"):
            self.run_sync("--apply")
        self.assertFalse((self.repo / ".zshrc").exists())

    def test_repository_symlink_cannot_write_back_to_home(self):
        (self.repo / ".claude").symlink_to(self.home / ".claude", target_is_directory=True)
        before = (self.home / ".claude/settings.json").read_bytes()
        with self.assertRaisesRegex(ValueError, "symlink"):
            self.run_sync("--apply")
        self.assertEqual((self.home / ".claude/settings.json").read_bytes(), before)
        self.assertFalse((self.repo / ".zshrc").exists())

if __name__ == "__main__":
    unittest.main()
