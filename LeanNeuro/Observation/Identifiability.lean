/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Dynamics.Discrete
import Mathlib.Logic.Function.Basic

/-!
# Exact reconstruction and identifiability

The observation map must be specified: a single measurement and an entire
measurement history are different maps. Noninjectivity of one instantaneous
measurement does not imply noninjectivity of a history. The results below concern
exact deterministic reconstruction of every state in the stated model domain;
they do not rule out approximate, probabilistic, or restricted-domain inference.
-/

namespace LeanNeuro.Observation

universe u v w

variable {State : Type u} {Observation : Type v}

/-- A decoder that exactly recovers every state from the specified observation. -/
def ExactDecoder (observe : State → Observation) (decode : Observation → State) : Prop :=
  ∀ state, decode (observe state) = state

/-- Exact recovery of all states requires the observation map to be injective. -/
theorem injective_of_exactDecoder {observe : State → Observation} {decode : Observation → State}
    (recovers : ExactDecoder observe decode) : Function.Injective observe := by
  intro left right same
  calc
    left = decode (observe left) := (recovers left).symm
    _ = decode (observe right) := congrArg decode same
    _ = right := recovers right

/-- A concrete observation collision forbids a decoder that is correct on every state. -/
theorem no_exactDecoder_of_collision (observe : State → Observation)
    (left right : State) (different : left ≠ right) (same : observe left = observe right) :
    ¬ ∃ decode, ExactDecoder observe decode := by
  rintro ⟨decode, recovers⟩
  exact different (injective_of_exactDecoder recovers same)

theorem no_exactDecoder_of_not_injective (observe : State → Observation)
    (not_injective : ¬ Function.Injective observe) :
    ¬ ∃ decode, ExactDecoder observe decode := by
  rintro ⟨decode, recovers⟩
  exact not_injective (injective_of_exactDecoder recovers)

/--
For a nonempty state space, injectivity is also sufficient for the *existence* of
an exact decoder. The classical inverse need not be computable or efficient.
-/
theorem exists_exactDecoder_iff_injective [Nonempty State] (observe : State → Observation) :
    (∃ decode, ExactDecoder observe decode) ↔ Function.Injective observe := by
  constructor
  · rintro ⟨decode, recovers⟩
    exact injective_of_exactDecoder recovers
  · intro injective
    exact ⟨Function.invFun observe, Function.leftInverse_invFun injective⟩

/-- Two measurements on the same state admit an exact decoder precisely when the
second distinguishes every pair left ambiguous by the first. This is an existence
criterion for a noiseless model; the measurements can also be entire trial traces. -/
theorem exists_exactDecoder_pair_iff [Nonempty State] {Extra : Type w}
    (first : State → Observation) (second : State → Extra) :
    (∃ decode, ExactDecoder (fun s => (first s, second s)) decode) ↔
      ∀ x y, first x = first y → second x = second y → x = y := by
  rw [exists_exactDecoder_iff_injective]
  constructor
  · intro injective x y hfirst hsecond
    exact injective (Prod.ext hfirst hsecond)
  · intro separates x y hpair
    exact separates x y (congrArg Prod.fst hpair) (congrArg Prod.snd hpair)

/--
If distinct states have identical traces for every common input sequence, no
fixed finite input experiment can exactly reconstruct all states from its trace.
This theorem concerns a fixed common input list, not arbitrary adaptive experiments.
-/
theorem no_history_decoder_of_indistinguishable
    {Input : Type v} {Output : Type w}
    (system : Dynamics.DiscreteSystem State Input Output)
    (left right : State) (different : left ≠ right)
    (same : system.Indistinguishable left right) (inputs : List Input) :
    ¬ ∃ decode : List Output → State,
      ExactDecoder (fun state => system.trace state inputs) decode :=
  no_exactDecoder_of_collision (fun state => system.trace state inputs)
    left right different (same inputs)

end LeanNeuro.Observation
