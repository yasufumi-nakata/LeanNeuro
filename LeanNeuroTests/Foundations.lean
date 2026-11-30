/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Emulation.Exact
import LeanNeuro.Observation.Identifiability

/-!
# Concrete examples for abstraction and reconstruction

The second bit in `hiddenSystem` is unobserved and never affects the first bit.
Projecting it away is an exact observational emulation, even though the projection
cannot support exact reconstruction of both original bits. These examples expose
the distinction between behavior preservation and complete state recovery.
-/

namespace LeanNeuroTests.Foundations

open LeanNeuro.Dynamics LeanNeuro.Emulation LeanNeuro.Observation

def visibleSystem : DiscreteSystem Bool Bool Bool where
  step := fun state input => Bool.xor state input
  observe := fun state => state

def hiddenSystem : DiscreteSystem (Bool × Bool) Bool Bool where
  step := fun state input => (Bool.xor state.1 input, state.2)
  observe := Prod.fst

def discardHiddenBit : ExactEmulation hiddenSystem visibleSystem where
  encode := Prod.fst
  step_commutes := fun _ _ => rfl
  observe_commutes := fun _ => rfl

theorem two_pulses_restore : visibleSystem.run false [true, true] = false := rfl

theorem pulse_trace : visibleSystem.trace false [true, true] = [false, true, false] := rfl

theorem projected_trace (state : Bool × Bool) (inputs : List Bool) :
    visibleSystem.trace state.1 inputs = hiddenSystem.trace state inputs :=
  discardHiddenBit.trace_encode state inputs

theorem hidden_bit_indistinguishable :
    hiddenSystem.Indistinguishable (false, false) (false, true) := by
  intro inputs
  exact (discardHiddenBit.trace_encode (false, false) inputs).symm.trans
    (discardHiddenBit.trace_encode (false, true) inputs)

theorem hidden_bit_no_decoder :
    ¬ ∃ decode : Bool → Bool × Bool, ExactDecoder Prod.fst decode := by
  exact no_exactDecoder_of_collision Prod.fst (false, false) (false, true) (by decide) rfl

theorem hidden_bit_no_history_decoder (inputs : List Bool) :
    ¬ ∃ decode : List Bool → Bool × Bool,
      ExactDecoder (fun state => hiddenSystem.trace state inputs) decode :=
  no_history_decoder_of_indistinguishable hiddenSystem (false, false) (false, true)
    (by decide) hidden_bit_indistinguishable inputs

theorem identity_is_reconstructible :
    ExactDecoder (id : Bool → Bool) id := fun _ => rfl

end LeanNeuroTests.Foundations
