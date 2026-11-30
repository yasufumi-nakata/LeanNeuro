/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Dynamics.Discrete

/-!
# Exact observation-preserving emulation

An encoding that commutes with every transition and preserves the specified
observation gives equal finite observation traces for all common input sequences.
The encoding need not be injective: hidden distinctions may be discarded if they
never affect the chosen observations. These are statements about explicit models,
not empirical equivalence of a brain and a device or a statement about consciousness.
-/

namespace LeanNeuro.Emulation

open Dynamics

universe u₁ u₂ u₃ v w

/-- A state map preserving both one-step dynamics and the chosen observation. -/
structure ExactEmulation
    {SourceState : Type u₁} {TargetState : Type u₂} {Input : Type v} {Output : Type w}
    (source : DiscreteSystem SourceState Input Output)
    (target : DiscreteSystem TargetState Input Output) where
  encode : SourceState → TargetState
  step_commutes : ∀ state input,
    encode (source.step state input) = target.step (encode state) input
  observe_commutes : ∀ state, target.observe (encode state) = source.observe state

namespace ExactEmulation

variable {SourceState : Type u₁} {MiddleState : Type u₂} {TargetState : Type u₃}
variable {Input : Type v} {Output : Type w}
variable {source : DiscreteSystem SourceState Input Output}
variable {middle : DiscreteSystem MiddleState Input Output}
variable {target : DiscreteSystem TargetState Input Output}

/-- The same encoding relates the states after any finite sequence of inputs. -/
theorem run_encode (emulation : ExactEmulation source target)
    (initial : SourceState) (inputs : List Input) :
    target.run (emulation.encode initial) inputs = emulation.encode (source.run initial inputs) := by
  induction inputs generalizing initial with
  | nil => rfl
  | cons input inputs inductionHypothesis =>
      simp only [DiscreteSystem.run_cons]
      rw [← emulation.step_commutes]
      exact inductionHypothesis (source.step initial input)

/-- Exact emulation preserves every sample, not just the final output. -/
theorem trace_encode (emulation : ExactEmulation source target)
    (initial : SourceState) (inputs : List Input) :
    target.trace (emulation.encode initial) inputs = source.trace initial inputs := by
  induction inputs generalizing initial with
  | nil => simp only [DiscreteSystem.trace_nil, emulation.observe_commutes]
  | cons input inputs inductionHypothesis =>
      simp only [DiscreteSystem.trace_cons, emulation.observe_commutes]
      rw [← emulation.step_commutes]
      rw [inductionHypothesis]

/-- In particular, the final observations agree. -/
theorem output_after_run (emulation : ExactEmulation source target)
    (initial : SourceState) (inputs : List Input) :
    target.observe (target.run (emulation.encode initial) inputs) =
      source.observe (source.run initial inputs) := by
  rw [emulation.run_encode, emulation.observe_commutes]

/-- Every system emulates itself using the identity encoding. -/
def identity (system : DiscreteSystem SourceState Input Output) : ExactEmulation system system where
  encode := fun state => state
  step_commutes := fun _ _ => rfl
  observe_commutes := fun _ => rfl

/-- Exact emulations compose, allowing a chain of representation changes. -/
def comp (first : ExactEmulation source middle) (second : ExactEmulation middle target) :
    ExactEmulation source target where
  encode := fun state => second.encode (first.encode state)
  step_commutes := by
    intro state input
    rw [first.step_commutes, second.step_commutes]
  observe_commutes := by
    intro state
    rw [second.observe_commutes, first.observe_commutes]

@[simp] theorem identity_encode (system : DiscreteSystem SourceState Input Output)
    (state : SourceState) : (identity system).encode state = state := rfl

@[simp] theorem comp_encode (first : ExactEmulation source middle)
    (second : ExactEmulation middle target) (state : SourceState) :
    (first.comp second).encode state = second.encode (first.encode state) := rfl

/-- The chosen observational equivalence is both preserved and reflected by the encoding. -/
theorem indistinguishable_iff (emulation : ExactEmulation source target)
    (left right : SourceState) :
    target.Indistinguishable (emulation.encode left) (emulation.encode right) ↔
      source.Indistinguishable left right := by
  simp only [DiscreteSystem.Indistinguishable, emulation.trace_encode]

end ExactEmulation
end LeanNeuro.Emulation
