"""整形検査が入力を変更せず、formatter の失敗をそのまま返すことを確かめる。"""

import io
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

from scripts.check_format import check_format


class CheckFormatTests(unittest.TestCase):
    def formatter_fixture(self):
        project = Path(__file__).resolve().parents[2]
        temporary = tempfile.TemporaryDirectory(dir=project / ".build")
        self.addCleanup(temporary.cleanup)
        root = Path(temporary.name)
        subprocess.run(["git", "init", "--quiet", str(root)], check=True)
        (root / ".gitignore").write_text(".build/\n")
        for name in ["flake.nix", ".swiftformat", ".prettierrc.json"]:
            shutil.copy2(project / name, root / name)
        return root

    def test_real_formatter_rejects_swift_and_json_without_changing_sources(self):
        root = self.formatter_fixture()
        swift = root / "Sample.swift"
        json = root / "sample.json"
        swift.write_text("struct Sample {\n    let value = 1\n}\n")
        json.write_text('{\n  "value": 1\n}\n')
        self.assertEqual(check_format(root), 0)
        for path, malformed in [
            (swift, "struct Sample{let value=1}\n"),
            (json, '{"value":1}\n'),
        ]:
            with self.subTest(language=path.suffix):
                formatted = path.read_text()
                path.write_text(malformed)
                try:
                    self.assertNotEqual(check_format(root), 0)
                    self.assertEqual(path.read_text(), malformed)
                finally:
                    path.write_text(formatted)

    def test_hook_checks_staged_swift_when_worktree_is_formatted(self):
        root = self.formatter_fixture()
        project = Path(__file__).resolve().parents[2]
        script = root / "scripts/check_format.py"
        script.parent.mkdir()
        shutil.copy2(project / "scripts/check_format.py", script)
        swift = root / "Sample.swift"
        malformed = "struct Sample{let value=1}\n"
        formatted = "struct Sample {\n    let value = 1\n}\n"
        catalog = root / "Sample.xcstrings"
        stale = '{"strings": {"key": {"extractionState": "stale"}}}'
        catalog.write_text(stale)
        swift.write_text(malformed)
        subprocess.run(["git", "add", "."], cwd=root, check=True)
        swift.write_text(formatted)
        catalog.write_text(stale.replace("stale", "manual"))
        (root / "Intent.xcstrings").write_text('{"strings": {}}')
        subprocess.run(["git", "add", "-N", "Intent.xcstrings"], cwd=root, check=True)

        self.assertEqual(check_format(root), 0)
        result = subprocess.run(
            [sys.executable, script],
            cwd=root,
            env={**os.environ, "CAPSAICIN_FMT_CHECK_INDEX": "1"},
            check=False,
            capture_output=True,
            text=True,
        )

        self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("Sample.swift", result.stdout + result.stderr)
        self.assertIn("Sample.xcstrings: key", result.stderr)
        self.assertEqual(swift.read_text(), formatted)
        self.assertEqual(
            subprocess.check_output(["git", "show", ":Sample.swift"], cwd=root),
            malformed.encode(),
        )

    def test_formatter_only_changes_temporary_copy(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            source = root / "flake.nix"
            source.write_text("{ a=1;}\n")
            (root / "AGENTS.md").write_text("# AGENTS\n")
            (root / "CLAUDE.md").symlink_to("AGENTS.md")
            (root / "EXTERNAL.md").symlink_to(root / "AGENTS.md")
            copies = []

            def format_copy(command, *, cwd, check):
                self.assertEqual(command, ["treefmt", "--ci", "--walk", "filesystem"])
                copy = Path(cwd)
                copies.append(copy)
                self.assertEqual((copy / "flake.nix").read_text(), source.read_text())
                (copy / "flake.nix").write_text("{ a = 1; }\n")
                (copy / "EXTERNAL.md").write_text(
                    "元のリンク先を変更してはならない。\n"
                )
                return SimpleNamespace(returncode=1)

            files = b"flake.nix\0AGENTS.md\0CLAUDE.md\0EXTERNAL.md\0deleted.nix\0flake.nix\0"
            with (
                patch(
                    "scripts.check_format.subprocess.check_output", return_value=files
                ),
                patch("scripts.check_format.subprocess.run", side_effect=format_copy),
            ):
                self.assertEqual(check_format(root), 1)
            self.assertEqual(source.read_text(), "{ a=1;}\n")
            self.assertEqual((root / "AGENTS.md").read_text(), "# AGENTS\n")
            self.assertFalse(copies[0].exists())

    def test_stale_string_catalog_keys_fail_even_when_formatter_passes(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            catalog = root / "Sample.xcstrings"
            files = b"Sample.xcstrings\0"
            for state, expected in [("manual", 0), ("stale", 1)]:
                with self.subTest(state=state):
                    catalog.write_text(
                        '{"strings": {"used": {}, "key": {"extractionState": "%s"}}}'
                        % state
                    )
                    with (
                        redirect_stderr(io.StringIO()) as stderr,
                        redirect_stdout(io.StringIO()) as stdout,
                        patch(
                            "scripts.check_format.subprocess.check_output",
                            return_value=files,
                        ),
                        patch(
                            "scripts.check_format.subprocess.run",
                            return_value=SimpleNamespace(returncode=0),
                        ),
                    ):
                        self.assertEqual(check_format(root), expected)
                    self.assertEqual(stdout.getvalue(), "")
                    self.assertEqual(
                        stderr.getvalue(),
                        "Stale String Catalog keys found; set extractionState to manual "
                        "for keys looked up dynamically, or remove unused keys.\n"
                        "  Sample.xcstrings: key\n"
                        if state == "stale"
                        else "",
                    )


if __name__ == "__main__":
    unittest.main()
