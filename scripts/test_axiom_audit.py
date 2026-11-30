#!/usr/bin/env python3
# Copyright (c) 2026 Yasufumi Nakata.
# SPDX-License-Identifier: Apache-2.0

"""Exercise the real Lean audit with compilable negative proof fixtures.

Run explicitly after the project libraries have been built:
    python3 scripts/test_axiom_audit.py

This is a standalone integration check, not a unittest-discovered pre-build
test. Fixtures are created only in a temporary .lake directory and removed
afterward. The production audit body is reused without changing its logic.
"""
from __future__ import annotations

import argparse
from dataclasses import dataclass
from pathlib import Path
import re
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
AUDIT = ROOT / "scripts" / "Audit.lean"
INSERTION = "open Lean Elab Command in\nrun_cmd do"


@dataclass(frozen=True)
class Fixture:
    name: str
    theorem: str
    rejected_axiom: str
    source: str


FIXTURES = (
    Fixture(
        name="transitive_custom_axiom",
        theorem="LeanNeuroTests.AuditFixture.transitiveCustom",
        rejected_axiom="ExternalFixture.hidden",
        source="""
namespace ExternalFixture
axiom hidden : False
theorem relay : False := hidden
end ExternalFixture

theorem LeanNeuroTests.AuditFixture.transitiveCustom : False :=
  ExternalFixture.relay
""",
    ),
    Fixture(
        name="locally_permitted_sorry",
        theorem="LeanNeuroTests.AuditFixture.incomplete",
        rejected_axiom="sorryAx",
        source="""
set_option warningAsError false in
theorem LeanNeuroTests.AuditFixture.incomplete : False := by
  sorry
""",
    ),
)

NATIVE_FIXTURE = Fixture(
    name="native_evaluation",
    theorem="LeanNeuroTests.AuditFixture.nativeEvaluation",
    rejected_axiom="LeanNeuroTests.AuditFixture.nativeEvaluation._native.native_decide",
    source="""
theorem LeanNeuroTests.AuditFixture.nativeEvaluation : (37 : Nat) = 37 := by
  native_decide
""",
)


def lean(path: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        ["lake", "env", "lean", "-DwarningAsError=true", str(path)],
        cwd=ROOT,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        check=False,
        timeout=120,
    )


def require_rejection(fixture: Fixture, prefix: str, body: str, folder: Path) -> None:
    # The baseline must compile. A parser error, missing import, or a fatal
    # warning therefore cannot be mistaken for the audit rejecting a proof.
    baseline_path = folder / f"{fixture.name}_baseline.lean"
    baseline_path.write_text(prefix + fixture.source, encoding="utf-8")
    baseline = lean(baseline_path)
    if baseline.returncode != 0:
        raise RuntimeError(
            f"Fixture {fixture.name} did not compile before the audit.\n"
            f"{baseline.stdout[-8000:]}"
        )

    audited_path = folder / f"{fixture.name}_audited.lean"
    audited_path.write_text(prefix + fixture.source + body, encoding="utf-8")
    audited = lean(audited_path)
    if audited.returncode == 0:
        raise RuntimeError(f"Audit incorrectly accepted fixture {fixture.name}.")
    if "LEANNEURO_AUDIT_OK" in audited.stdout:
        raise RuntimeError(f"Audit emitted a success marker for fixture {fixture.name}.")

    # Check the named project's actual axiom-dependency error. A generic
    # nonzero process exit is insufficient evidence that the audit worked.
    error = re.search(
        r"Disallowed axiom dependency in\s+"
        + r"(?:_private\.[^\s:]+\.)?"
        + re.escape(fixture.theorem)
        + r"(?:\.[^\s:]*)?\s*:\s*(?:#)?\[([^\]]*)\]",
        audited.stdout,
        re.DOTALL,
    )
    if error is None or fixture.rejected_axiom not in error.group(1):
        raise RuntimeError(
            f"Fixture {fixture.name} failed without the required named axiom rejection.\n"
            f"{audited.stdout[-8000:]}"
        )
    print(
        f"PASS {fixture.name}: baseline compiled; audit rejected "
        f"{fixture.rejected_axiom} through {fixture.theorem}.",
        flush=True,
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--include-native",
        action="store_true",
        help="also verify rejection of a native_decide proof",
    )
    args = parser.parse_args()
    text = AUDIT.read_text(encoding="utf-8")
    if text.count(INSERTION) != 1:
        print("Cannot locate the production audit body unambiguously.", file=sys.stderr)
        return 1
    prefix, tail = text.split(INSERTION, 1)
    body = "\n" + INSERTION + tail
    fixtures = FIXTURES + ((NATIVE_FIXTURE,) if args.include_native else ())
    temporary_root = ROOT / ".lake"
    temporary_root.mkdir(exist_ok=True)
    try:
        with tempfile.TemporaryDirectory(prefix="axiom_audit_", dir=temporary_root) as folder:
            for fixture in fixtures:
                require_rejection(fixture, prefix, body, Path(folder))
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as error:
        print(f"Axiom audit regression failed: {error}", file=sys.stderr)
        return 1
    print(f"All {len(fixtures)} dynamic axiom-audit regressions passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
