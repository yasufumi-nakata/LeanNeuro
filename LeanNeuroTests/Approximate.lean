/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Emulation.Approximate
import Mathlib.Tactic.NormNum

/-!
# Finite-horizon error examples

A constant source state and a target with unit drift realize the linear error
budget. This is an abstract dynamical example, not a validated neural model.
-/

namespace LeanNeuroTests.Approximate

open LeanNeuro.Dynamics LeanNeuro.Emulation

def zeroSystem : DiscreteSystem Unit Unit ℝ where
  step := fun _ _ => ()
  observe := fun _ => 0

def driftSystem : DiscreteSystem ℝ Unit ℝ where
  step := fun state _ => state + 1
  observe := fun state => state

def unitDrift : ApproximateEmulation zeroSystem driftSystem where
  encode := fun _ => 0
  amplification := 1
  perStepError := 1
  amplification_nonneg := by norm_num
  perStepError_nonneg := by norm_num
  step_error := by
    intro sourceState targetState input
    change dist (targetState + 1) (0 : ℝ) ≤ 1 * dist targetState 0 + 1
    simpa only [Real.dist_eq, sub_zero, one_mul, abs_one] using abs_add_le targetState (1 : ℝ)

theorem unit_drift_error (inputs : List Unit) :
    dist (driftSystem.run 0 inputs) 0 ≤ (inputs.length : ℝ) := by
  simpa only [unitDrift, mul_one] using unitDrift.state_error_bound_one rfl () inputs

theorem drift_run (initial : ℝ) (inputs : List Unit) :
    driftSystem.run initial inputs = initial + (inputs.length : ℝ) := by
  induction inputs generalizing initial with
  | nil => simp only [DiscreteSystem.run_nil, List.length_nil, Nat.cast_zero, add_zero]
  | cons input inputs inductionHypothesis =>
      rw [DiscreteSystem.run_cons, inductionHypothesis]
      simp only [List.length_cons, Nat.cast_add, Nat.cast_one]
      change (initial + 1) + (inputs.length : ℝ) = initial + ((inputs.length : ℝ) + 1)
      ring

theorem ten_small_errors : errorBudget 1 (1 / 10) 10 0 = 1 := by
  rw [errorBudget_one]
  norm_num

theorem initial_error_amplification : errorBudget 2 0 3 1 = 8 := by
  rw [errorBudget_zero_local]
  norm_num

end LeanNeuroTests.Approximate
