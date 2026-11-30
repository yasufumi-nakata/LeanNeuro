#!/usr/bin/env python3
# Copyright (c) 2026 Yasufumi Nakata.
# SPDX-License-Identifier: Apache-2.0

"""Fetch the Mathlib cache for imports used by this project and their dependencies.

Passing only the project root modules does not traverse LeanNeuro imports in
Mathlib's cache client. Inspect every project source instead, including the
executable and proof audit. Never call `cache get` with an empty module list:
that would download all of Mathlib.
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

from check_proofs import IMPORT, ROOT, code_only, project_sources


def mathlib_imports(root: Path = ROOT) -> list[str]:
    paths = set(project_sources(root).values())
    paths.update(root / name for name in ("Main.lean", "scripts/Audit.lean"))
    modules: set[str] = set()
    for path in paths:
        if path.is_file():
            code = code_only(path.read_text(encoding="utf-8"))
            for line in IMPORT.findall(code):
                modules.update(name for name in line.split()
                               if name == "Mathlib" or name.startswith("Mathlib."))
    return sorted(modules)


def main(root: Path = ROOT) -> int:
    modules = mathlib_imports(root)
    if not modules:
        print("No Mathlib imports found; skipping cache download.")
        return 0
    command = ["lake", "exe", "cache", "get", *modules]
    print("+ " + " ".join(command), flush=True)
    env = dict(os.environ, MATHLIB_NO_CACHE_ON_UPDATE="1")
    env.setdefault("MATHLIB_CACHE_GET_URL", "https://cache.mathlib.org/mathlib4")
    try:
        return subprocess.run(command, cwd=root, env=env, check=False).returncode
    except OSError as error:
        print(f"Mathlib cache download failed: {error}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
