/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import Mathlib.Data.List.Basic

/-!
# Input-driven discrete systems

The state and observation spaces are explicit model choices. A trace contains the
initial observation, followed by one observation after every supplied input. Thus
an input list of length `n` produces `n + 1` observations.
-/

namespace LeanNeuro.Dynamics

universe u v w

/-- A deterministic discrete-time model with a chosen observation function. -/
structure DiscreteSystem (State : Type u) (Input : Type v) (Output : Type w) where
  step : State → Input → State
  observe : State → Output

namespace DiscreteSystem

variable {State : Type u} {Input : Type v} {Output : Type w}

/-- Apply inputs in list order, returning the state after the final input. -/
def run (system : DiscreteSystem State Input Output) (initial : State) :
    List Input → State
  | [] => initial
  | input :: inputs => run system (system.step initial input) inputs

/-- Observe the initial state and every subsequent state, including the last. -/
def trace (system : DiscreteSystem State Input Output) (initial : State) :
    List Input → List Output
  | [] => [system.observe initial]
  | input :: inputs => system.observe initial :: trace system (system.step initial input) inputs

@[simp] theorem run_nil (system : DiscreteSystem State Input Output) (initial : State) :
    system.run initial [] = initial := rfl

@[simp] theorem run_cons (system : DiscreteSystem State Input Output)
    (initial : State) (input : Input) (inputs : List Input) :
    system.run initial (input :: inputs) = system.run (system.step initial input) inputs := rfl

@[simp] theorem trace_nil (system : DiscreteSystem State Input Output) (initial : State) :
    system.trace initial [] = [system.observe initial] := rfl

@[simp] theorem trace_cons (system : DiscreteSystem State Input Output)
    (initial : State) (input : Input) (inputs : List Input) :
    system.trace initial (input :: inputs) =
      system.observe initial :: system.trace (system.step initial input) inputs := rfl

/-- Running two input batches is equivalent to running their concatenation. -/
theorem run_append (system : DiscreteSystem State Input Output) (initial : State)
    (front back : List Input) :
    system.run initial (front ++ back) = system.run (system.run initial front) back := by
  induction front generalizing initial with
  | nil => rfl
  | cons input inputs inductionHypothesis =>
      simpa only [List.cons_append, run_cons] using
        inductionHypothesis (system.step initial input)

/-- The trace convention records exactly one more observation than inputs. -/
@[simp] theorem trace_length (system : DiscreteSystem State Input Output)
    (initial : State) (inputs : List Input) :
    (system.trace initial inputs).length = inputs.length + 1 := by
  induction inputs generalizing initial with
  | nil => rfl
  | cons input inputs inductionHypothesis =>
      simp only [trace_cons, List.length_cons, inductionHypothesis]

/-- The first sample is taken before any input is applied. -/
@[simp] theorem trace_head (system : DiscreteSystem State Input Output)
    (initial : State) (inputs : List Input) :
    (system.trace initial inputs).head? = some (system.observe initial) := by
  cases inputs <;> rfl

/-- An invariant closed under every one-step update holds after every finite input list. -/
theorem run_invariant (system : DiscreteSystem State Input Output)
    (property : State → Prop)
    (step_preserves : ∀ state input, property state → property (system.step state input))
    (initial : State) (initial_holds : property initial) (inputs : List Input) :
    property (system.run initial inputs) := by
  induction inputs generalizing initial with
  | nil => exact initial_holds
  | cons input inputs inductionHypothesis =>
      exact inductionHypothesis (system.step initial input)
        (step_preserves initial input initial_holds)

/-- Two states give the same chosen observations for every finite common input list. -/
def Indistinguishable (system : DiscreteSystem State Input Output) (left right : State) : Prop :=
  ∀ inputs, system.trace left inputs = system.trace right inputs

theorem indistinguishable_refl (system : DiscreteSystem State Input Output) (state : State) :
    system.Indistinguishable state state := fun _ => rfl

theorem indistinguishable_symm (system : DiscreteSystem State Input Output)
    {left right : State} (same : system.Indistinguishable left right) :
    system.Indistinguishable right left := fun inputs => (same inputs).symm

theorem indistinguishable_trans (system : DiscreteSystem State Input Output)
    {first second third : State}
    (first_second : system.Indistinguishable first second)
    (second_third : system.Indistinguishable second third) :
    system.Indistinguishable first third :=
  fun inputs => (first_second inputs).trans (second_third inputs)

end DiscreteSystem
end LeanNeuro.Dynamics
