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
