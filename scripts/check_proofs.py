#!/usr/bin/env python3
# Copyright (c) 2026 Yasufumi Nakata.
# SPDX-License-Identifier: Apache-2.0

"""Build every project root and reject incomplete or extra-axiom proofs.

The lexical check is an early contributor guard. The Lean audit checks
transitive dependencies; leanchecker in CI separately replays compiled proofs.
This script is not a sandbox for hostile Lean metaprograms.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ROOT_MODULES = ("LeanNeuro", "LeanNeuroTests")
FORBIDDEN = re.compile(
    r"\b(?:sorry|admit|axiom|native_decide|ofReduceBool|ofReduceNat|trustCompiler)\b"
    r"|debug\.skipKernelTC|debug\.skipKernelTCCheck|decide\s*\+\s*native"
)
IMPORT = re.compile(r"^\s*(?:(?:public|private)\s+)?import\s+([^\n]+)", re.MULTILINE)
# Lean raw strings close with the same number of # characters they open with.
# Match literals at token boundaries, leaving identifier apostrophes intact.
RAW_STRING_START = re.compile(r'(?<![\w\'.!?])r(#*)"')
CHAR_LITERAL = re.compile(
    r"""(?<![\w'.!?])'(?:[^'\\]|\\(?:[\\'"nrt]|x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}))'"""
)


def code_only(source: str) -> str:
    """Mask comments and string/character literals, preserving source positions."""
    out = list(source)
    i, depth = 0, 0
    in_string = False
    while i < len(source):
        if depth:
            if source.startswith("/-", i):
                depth += 1
                out[i:i + 2] = "  "
                i += 2
            elif source.startswith("-/", i):
                depth -= 1
                out[i:i + 2] = "  "
                i += 2
            else:
                if source[i] != "\n":
                    out[i] = " "
                i += 1
        elif in_string:
            if source[i] == "\\" and i + 1 < len(source):
                out[i] = " "
                if source[i + 1] != "\n":
                    out[i + 1] = " "
                i += 2
            else:
                in_string = source[i] != '"'
                if source[i] != "\n":
                    out[i] = " "
                i += 1
        elif source.startswith("/-", i):
            depth = 1
            out[i:i + 2] = "  "
            i += 2
        elif source.startswith("--", i):
            end = source.find("\n", i)
            end = len(source) if end == -1 else end
            out[i:end] = " " * (end - i)
            i = end
        elif raw := RAW_STRING_START.match(source, i):
            closing = '"' + raw[1]
            end = source.find(closing, raw.end())
            end = len(source) if end == -1 else end + len(closing)
            out[i:end] = ["\n" if char == "\n" else " " for char in source[i:end]]
            i = end
        elif literal := CHAR_LITERAL.match(source, i):
            end = literal.end()
            out[i:end] = ["\n" if char == "\n" else " " for char in source[i:end]]
            i = end
        elif source[i] == '"':
            in_string = True
            out[i] = " "
            i += 1
        else:
            i += 1
    return "".join(out)


def project_sources(root: Path = ROOT) -> dict[str, Path]:
    sources = {name: root / f"{name}.lean" for name in ROOT_MODULES}
    for name in ROOT_MODULES:
        for path in (root / name).rglob("*.lean"):
            sources[".".join(path.relative_to(root).with_suffix("").parts)] = path
    return sources


def static_errors(root: Path = ROOT) -> tuple[list[str], int]:
    sources = project_sources(root)
    errors: list[str] = []
    imports: dict[str, list[str]] = {}
    for module, path in sources.items():
        if not path.is_file():
            errors.append(f"Missing root module: {path.relative_to(root)}")
            continue
        code = code_only(path.read_text(encoding="utf-8"))
        imports[module] = [name for line in IMPORT.findall(code) for name in line.split()]
        for match in FORBIDDEN.finditer(code):
            line = code[:match.start()].count("\n") + 1
            errors.append(f"{path.relative_to(root)}:{line}: forbidden proof escape {match.group()}")
    # The executable is not a proof-library root, but must obey the same source policy.
    main = root / "Main.lean"
    if main.is_file():
        for match in FORBIDDEN.finditer(code_only(main.read_text(encoding="utf-8"))):
            errors.append(f"Main.lean: forbidden proof escape {match.group()}")
    reached: set[str] = set()

    def visit(module: str) -> None:
        if module in reached or module not in sources:
            return
        reached.add(module)
        for dependency in imports.get(module, []):
            visit(dependency)

    for module in ROOT_MODULES:
        visit(module)
    for module in sorted(set(sources) - reached):
        errors.append(f"Unaudited module: {module}; import it from a project root")
    return errors, len(sources)


def run(command: list[str]) -> subprocess.CompletedProcess[str]:
    print("+ " + " ".join(command), flush=True)
    result = subprocess.run(command, cwd=ROOT, text=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, check=False)
    print(result.stdout, end="", flush=True)
    if result.returncode:
        raise RuntimeError(f"Command failed with exit code {result.returncode}")
    return result


def provenance() -> dict:
    paths = set(project_sources().values())
    paths.update(ROOT / name for name in
                 ("Main.lean", "lean-toolchain", "lakefile.toml", "lake-manifest.json", "scripts/Audit.lean"))
    paths.update((ROOT / "scripts").glob("*.py"))
    digest = hashlib.sha256()
    for path in sorted(paths):
        if path.is_file():
            digest.update(str(path.relative_to(ROOT)).encode() + b"\0" + path.read_bytes() + b"\0")
    revision = subprocess.run(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True,
                              capture_output=True, check=False)
    changes = subprocess.run(["git", "status", "--porcelain"], cwd=ROOT, text=True,
                             capture_output=True, check=False)
    return {
        "checked_at_utc": datetime.now(timezone.utc).isoformat(),
        "git_revision": revision.stdout.strip() if revision.returncode == 0 else None,
        "working_tree_dirty": bool(changes.stdout.strip()) if changes.returncode == 0 else None,
        "source_sha256": digest.hexdigest(),
    }


def write_report(path: Path | None, report: dict) -> None:
    """Replace the old report atomically, including for a failed validation."""
    if path is not None:
        path.parent.mkdir(parents=True, exist_ok=True)
        temporary = path.with_name(path.name + ".tmp")
        temporary.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
        temporary.replace(path)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--static-only", action="store_true",
                        help="check source policy and module coverage without Lean")
    parser.add_argument("--report", type=Path,
                        help="write the actual audit result to this JSON path")
    args = parser.parse_args()
    identity = provenance()
    write_report(args.report, {**identity, "status": "running"})
    errors, module_count = static_errors()
    if errors:
        print("\n".join(errors), file=sys.stderr)
        write_report(args.report, {**identity, "status": "failed", "errors": errors})
        return 1
    print(f"Source policy and import coverage passed ({module_count} modules).")
    if args.static_only:
        write_report(args.report, {**identity, "status": "static_checks_passed",
                                  "project_modules": module_count, "proof_audit_run": False})
        return 0
    try:
        run(["lake", "build", "LeanNeuro", "LeanNeuroTests", "leanneuro_demo"])
        audited = run(["lake", "env", "lean", "-DwarningAsError=true", "scripts/Audit.lean"])
    except (OSError, RuntimeError) as error:
        print(f"Proof validation failed: {error}", file=sys.stderr)
        write_report(args.report, {**identity, "status": "failed", "errors": [str(error)]})
        return 1
    match = re.search(r"LEANNEURO_AUDIT_OK declarations=(\d+) theorems=(\d+)", audited.stdout)
    if not match:
        print("Proof validation failed: missing Lean audit success marker", file=sys.stderr)
        write_report(args.report, {**identity, "status": "failed", "errors": ["Missing audit marker"]})
        return 1
    theorem_names = sorted(set(re.findall(r"AUDIT_THEOREM (\S+) :", audited.stdout)))
    summary = {
        **identity,
        "status": "passed",
        "toolchain": (ROOT / "lean-toolchain").read_text().strip(),
        "project_modules": module_count,
        "audited_declarations": int(match[1]),
        "audited_theorems_including_generated": int(match[2]),
        "allowed_axioms": ["propext", "Classical.choice", "Quot.sound"],
        "theorem_names": theorem_names,
        "scope": "Model-relative Lean proofs; no empirical neuroscience validation.",
    }
    write_report(args.report, summary)
    print(f"Proof validation passed: {match[1]} declarations, {match[2]} theorems "
          "(including generated auxiliaries).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
