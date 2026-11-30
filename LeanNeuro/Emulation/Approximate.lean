/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Dynamics.Discrete
import Mathlib.Topology.MetricSpace.Basic
import Mathlib.Tactic.Ring

/-!
# Finite-horizon approximate emulation

The one-step error hypothesis is explicit. It must be established for the chosen
source, target, encoding and metric before using these results. In particular,
passive membrane contraction alone does not establish this hypothesis for a
threshold-and-reset neuron model.

The recursive budget is the discrete error recurrence
`B(0) = initialError`, `B(n + 1) = amplification * B(n) + perStepError`.
-/

namespace LeanNeuro.Emulation

open Dynamics

/-- Accumulated state error under a fixed nonnegative amplification and local error budget. -/
def errorBudget (amplification perStepError : ℝ) : ℕ → ℝ → ℝ
  | 0, initialError => initialError
  | n + 1, initialError => amplification * errorBudget amplification perStepError n initialError +
      perStepError

@[simp] theorem errorBudget_zero (amplification perStepError initialError : ℝ) :
    errorBudget amplification perStepError 0 initialError = initialError := rfl

@[simp] theorem errorBudget_succ (amplification perStepError initialError : ℝ) (n : ℕ) :
    errorBudget amplification perStepError (n + 1) initialError =
      amplification * errorBudget amplification perStepError n initialError + perStepError := rfl

/-- Increasing the initial error cannot improve the bound when amplification is nonnegative. -/
theorem errorBudget_mono (amplification perStepError : ℝ)
    (amplification_nonneg : 0 ≤ amplification) (n : ℕ)
    {first second : ℝ} (initial_le : first ≤ second) :
    errorBudget amplification perStepError n first ≤
      errorBudget amplification perStepError n second := by
  induction n with
  | zero => exact initial_le
  | succ n inductionHypothesis =>
      exact add_le_add
        (mul_le_mul_of_nonneg_left inductionHypothesis amplification_nonneg) (le_refl perStepError)

/-- Moving the first update into the initial budget produces the same total budget. -/
theorem errorBudget_step_initial (amplification perStepError initialError : ℝ) (n : ℕ) :
    errorBudget amplification perStepError n (amplification * initialError + perStepError) =
      errorBudget amplification perStepError (n + 1) initialError := by
  induction n with
  | zero => rfl
  | succ n inductionHypothesis =>
      simp only [errorBudget_succ, inductionHypothesis]

/-- A nonexpansive one-step comparison (`L = 1`) gives linear accumulation. -/
theorem errorBudget_one (perStepError initialError : ℝ) (n : ℕ) :
    errorBudget 1 perStepError n initialError = initialError + (n : ℝ) * perStepError := by
  induction n with
  | zero => simp only [errorBudget_zero, Nat.cast_zero, zero_mul, add_zero]
  | succ n inductionHypothesis =>
      simp only [errorBudget_succ, inductionHypothesis, one_mul, Nat.cast_add, Nat.cast_one]
      ring

/-- With zero local discrepancy, only amplification of the initial error remains. -/
theorem errorBudget_zero_local (amplification initialError : ℝ) (n : ℕ) :
    errorBudget amplification 0 n initialError = amplification ^ n * initialError := by
  induction n with
  | zero => simp only [errorBudget_zero, pow_zero, one_mul]
  | succ n inductionHypothesis =>
      simp only [errorBudget_succ, inductionHypothesis, add_zero, pow_succ]
      ring

universe u₁ u₂ v w

/--
A model encoding with a uniform one-step state error bound. This definition does
not assert that arbitrary neuroscience models satisfy such a bound.
-/
structure ApproximateEmulation
    {SourceState : Type u₁} {TargetState : Type u₂} {Input : Type v} {Output : Type w}
    [MetricSpace TargetState]
    (source : DiscreteSystem SourceState Input Output)
    (target : DiscreteSystem TargetState Input Output) where
  encode : SourceState → TargetState
  amplification : ℝ
  perStepError : ℝ
  amplification_nonneg : 0 ≤ amplification
  perStepError_nonneg : 0 ≤ perStepError
  step_error : ∀ sourceState targetState input,
    dist (target.step targetState input) (encode (source.step sourceState input)) ≤
      amplification * dist targetState (encode sourceState) + perStepError

namespace ApproximateEmulation

variable {SourceState : Type u₁} {TargetState : Type u₂}
variable {Input : Type v} {Output : Type w} [MetricSpace TargetState]
variable {source : DiscreteSystem SourceState Input Output}
variable {target : DiscreteSystem TargetState Input Output}

/-- The explicit one-step hypothesis propagates to any finite common input sequence. -/
theorem state_error_bound (emulation : ApproximateEmulation source target)
    (sourceInitial : SourceState) (targetInitial : TargetState) (inputs : List Input) :
    dist (target.run targetInitial inputs) (emulation.encode (source.run sourceInitial inputs)) ≤
      errorBudget emulation.amplification emulation.perStepError inputs.length
        (dist targetInitial (emulation.encode sourceInitial)) := by
  induction inputs generalizing sourceInitial targetInitial with
  | nil => exact le_refl _
  | cons input inputs inductionHypothesis =>
      simp only [DiscreteSystem.run_cons, List.length_cons]
      calc
        dist (target.run (target.step targetInitial input) inputs)
            (emulation.encode (source.run (source.step sourceInitial input) inputs)) ≤
            errorBudget emulation.amplification emulation.perStepError inputs.length
              (dist (target.step targetInitial input)
                (emulation.encode (source.step sourceInitial input))) :=
          inductionHypothesis (source.step sourceInitial input) (target.step targetInitial input)
        _ ≤ errorBudget emulation.amplification emulation.perStepError inputs.length
              (emulation.amplification * dist targetInitial (emulation.encode sourceInitial) +
                emulation.perStepError) :=
          errorBudget_mono _ _ emulation.amplification_nonneg _
            (emulation.step_error sourceInitial targetInitial input)
        _ = _ := errorBudget_step_initial _ _ _ _

/-- Exact initialization and unit amplification give at most `n * perStepError` state error. -/
theorem state_error_bound_one (emulation : ApproximateEmulation source target)
    (unit_amplification : emulation.amplification = 1)
    (sourceInitial : SourceState) (inputs : List Input) :
    dist (target.run (emulation.encode sourceInitial) inputs)
      (emulation.encode (source.run sourceInitial inputs)) ≤
        (inputs.length : ℝ) * emulation.perStepError := by
  simpa only [unit_amplification, dist_self, errorBudget_one, zero_add] using
    emulation.state_error_bound sourceInitial (emulation.encode sourceInitial) inputs

/--
An output bound additionally requires an observation Lipschitz bound and exact
agreement of observations on encoded states. State closeness alone is insufficient.
-/
theorem output_error_bound [MetricSpace Output]
    (emulation : ApproximateEmulation source target) (outputFactor : ℝ)
    (outputFactor_nonneg : 0 ≤ outputFactor)
    (observe_lipschitz : ∀ first second,
      dist (target.observe first) (target.observe second) ≤ outputFactor * dist first second)
    (observe_encode : ∀ state, target.observe (emulation.encode state) = source.observe state)
    (sourceInitial : SourceState) (targetInitial : TargetState) (inputs : List Input) :
    dist (target.observe (target.run targetInitial inputs))
      (source.observe (source.run sourceInitial inputs)) ≤
        outputFactor * errorBudget emulation.amplification emulation.perStepError inputs.length
          (dist targetInitial (emulation.encode sourceInitial)) := by
  rw [← observe_encode]
  exact (observe_lipschitz _ _).trans
    (mul_le_mul_of_nonneg_left
      (emulation.state_error_bound sourceInitial targetInitial inputs) outputFactor_nonneg)

end ApproximateEmulation
end LeanNeuro.Emulation
