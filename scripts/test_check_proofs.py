# Copyright (c) 2026 Yasufumi Nakata.
# SPDX-License-Identifier: Apache-2.0

"""Regression tests for failures that could silently escape the proof gate."""
import json
import tempfile
import unittest
from pathlib import Path

from check_proofs import FORBIDDEN, code_only, static_errors, write_report


class ProofGateTests(unittest.TestCase):
    def test_failed_report_replaces_previous_success(self):
        with tempfile.TemporaryDirectory() as directory:
            report = Path(directory) / "audit.json"
            write_report(report, {"status": "passed"})
            write_report(report, {"status": "failed", "errors": ["deliberate regression"]})
            self.assertEqual(json.loads(report.read_text())["status"], "failed")

    def test_proof_escapes_are_rejected(self):
        for term in ("sorry", "admit", "axiom bad : False", "native_decide",
                     "decide +native", "Lean.ofReduceBool", "set_option debug.skipKernelTC true"):
            with self.subTest(term=term):
                self.assertIsNotNone(FORBIDDEN.search(code_only(term)))

    def test_nested_comments_and_documentation_are_not_proofs(self):
        source = '/- sorry /- axiom bad -/ admit -/\n-- native_decide\n#eval "sorry"\ntheorem ok : True := by trivial\n'
        masked = code_only(source)
        self.assertIsNone(FORBIDDEN.search(masked))
        self.assertEqual(source.count("\n"), masked.count("\n"))

    def test_raw_strings_preserve_following_proof_escapes(self):
        # These are valid Lean literals, including a raw trailing backslash,
        # embedded quotes, and a quote followed by too few closing # characters.
        literals = (
            'r"sorry\\"',
            'r#"say "sorry" now"#',
            'r##"say "# sorry\n"native_decide" now"##',
        )
        for literal in literals:
            with self.subTest(literal=literal):
                prefix = f"def message : String := {literal}\n"
                self.assertIsNone(FORBIDDEN.search(code_only(prefix)))
                source = prefix + "theorem unfinished : True := by sorry\n"
                masked = code_only(source)
                findings = list(FORBIDDEN.finditer(masked))
                self.assertEqual([match.group() for match in findings], ["sorry"])
                self.assertEqual(findings[0].start(), source.rindex("sorry"))
                self.assertEqual(len(source), len(masked))
                self.assertEqual(source.count("\n"), masked.count("\n"))

    def test_character_literals_do_not_hide_following_proofs(self):
        literals = ("'a'", "'λ'", "'\"'", r"'\\'", r"'\''", r"'\x22'", r"'\u0022'")
        for literal in literals:
            with self.subTest(literal=literal):
                source = (f"def marker : Char := {literal}\n"
                          "theorem unfinished : True := by sorry\n")
                masked = code_only(source)
                findings = list(FORBIDDEN.finditer(masked))
                self.assertEqual([match.group() for match in findings], ["sorry"])
                self.assertEqual(findings[0].start(), source.rindex("sorry"))
                self.assertEqual(len(source), len(masked))
                self.assertEqual(source.count("\n"), masked.count("\n"))

    def test_identifier_apostrophes_are_not_character_literals(self):
        source = ("def value'a' : Nat := 1\n"
                  "def value' : Nat := value'a'\n"
                  "def value'' : Nat := value'\n"
                  "theorem unfinished : True := by sorry\n")
        self.assertEqual(code_only(source), source)
        self.assertIsNotNone(FORBIDDEN.search(code_only(source)))

    def test_raw_prefix_inside_token_is_not_a_literal(self):
        source = ('macro "reader" message:str : command => `(command| #check $message)\n'
                  'reader"say \\"sorry\\" now"\n')
        self.assertIsNone(FORBIDDEN.search(code_only(source)))
        self.assertIn('\nreader', code_only(source))

    def test_a_new_unimported_module_fails(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "LeanNeuro.lean").write_text("")
            (root / "LeanNeuroTests.lean").write_text("import LeanNeuro\n")
            (root / "LeanNeuro").mkdir()
            (root / "LeanNeuro" / "Hidden.lean").write_text("theorem hidden : True := by trivial\n")
            errors, _ = static_errors(root)
            self.assertTrue(any("Unaudited module: LeanNeuro.Hidden" in error for error in errors))
            (root / "LeanNeuro.lean").write_text("import LeanNeuro.Hidden\n")
            self.assertEqual(static_errors(root)[0], [])


if __name__ == "__main__":
    unittest.main()
