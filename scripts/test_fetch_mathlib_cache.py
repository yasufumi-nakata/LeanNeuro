# Copyright (c) 2026 Yasufumi Nakata.
# SPDX-License-Identifier: Apache-2.0

"""Regressions for bounded Mathlib cache downloads on a fresh CI runner."""
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import fetch_mathlib_cache as cache


class CacheSelectionTests(unittest.TestCase):
    def test_scans_nested_sources_tests_executable_and_audit(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            files = {
                "LeanNeuro.lean": "import LeanNeuro.Nested.Model\n",
                "LeanNeuro/Nested/Model.lean":
                    "import Mathlib.Data.List.Basic\n/- import Mathlib -/\n",
                "LeanNeuroTests.lean": "import LeanNeuroTests.Example\n",
                "LeanNeuroTests/Example.lean":
                    "import Mathlib.Data.Rat.Defs Mathlib.Data.List.Basic\n",
                "Main.lean": "import Mathlib.Tactic.NormNum\n-- import Mathlib\n",
                "scripts/Audit.lean": "import Mathlib.Logic.Function.Basic\n",
            }
            for name, source in files.items():
                path = root / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(source, encoding="utf-8")
            self.assertEqual(cache.mathlib_imports(root), [
                "Mathlib.Data.List.Basic", "Mathlib.Data.Rat.Defs",
                "Mathlib.Logic.Function.Basic", "Mathlib.Tactic.NormNum",
            ])

    def test_empty_selection_never_downloads_all_mathlib(self):
        with tempfile.TemporaryDirectory() as directory, \
                patch.object(cache.subprocess, "run") as run:
            self.assertEqual(cache.main(Path(directory)), 0)
            run.assert_not_called()

    def test_download_failure_is_propagated_and_update_cache_is_disabled(self):
        with tempfile.TemporaryDirectory() as directory, \
                patch.object(cache.subprocess, "run") as run:
            root = Path(directory)
            (root / "LeanNeuro.lean").write_text("import Mathlib.Data.List.Basic\n")
            run.return_value.returncode = 7
            self.assertEqual(cache.main(root), 7)
            self.assertEqual(run.call_args.args[0], [
                "lake", "exe", "cache", "get", "Mathlib.Data.List.Basic",
            ])
            self.assertEqual(run.call_args.kwargs["env"]["MATHLIB_NO_CACHE_ON_UPDATE"], "1")


if __name__ == "__main__":
    unittest.main()
