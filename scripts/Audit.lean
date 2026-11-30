/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import Lean
import LeanNeuro
import LeanNeuroTests

/-!
Inspect the transitive axiom dependencies of declarations from project modules
or project namespaces. This is a reproducible project proof-hygiene check,
not an independent kernel or a defense against malicious compiler plugins.
-/

open Lean Elab Command in
run_cmd do
  let env ← getEnv
  let allowed : Array Name := #[`propext, `Classical.choice, `Quot.sound]
  let mut declarations : Nat := 0
  let mut theorems : Nat := 0
  let isProject := fun name => (`LeanNeuro).isPrefixOf name || (`LeanNeuroTests).isPrefixOf name
  let names := env.constants.toList.filter fun (name, _) =>
    isProject name || (match env.getModuleIdxFor? name with
      | none => false
      | some index => (env.header.moduleNames[index.toNat]?).any isProject)
  for (name, info) in names do
    let axioms ← Lean.collectAxioms name
    let rejected := axioms.filter fun ax => !allowed.contains ax
    unless rejected.isEmpty do
      throwError "Disallowed axiom dependency in {name}: {rejected}"
    declarations := declarations + 1
    match info with
    | .thmInfo _ =>
        theorems := theorems + 1
        logInfo m!"AUDIT_THEOREM {name} : {axioms}"
    | _ => pure ()
  if theorems == 0 then
    throwError "No project theorems found; refusing an empty audit"
  logInfo m!"LEANNEURO_AUDIT_OK declarations={declarations} theorems={theorems}"
