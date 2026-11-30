/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Neurons.System
import Mathlib.Data.Rat.Defs
import Mathlib.Tactic.NormNum

/-!
# An executable, exact-arithmetic neuron example

These numbers are dimensionless illustrative parameters. They are not a fit to
a biological neuron. Each list element represents one abstract time step.
-/

namespace LeanNeuro.Examples

/-- A rational neuron: half retention, threshold 3/4, reset to zero. -/
def rationalLIF : Neurons.LIFParams ℚ where
  membrane := {
    decay := 1 / 2
    decay_nonneg := by norm_num
    decay_le_one := by norm_num
  }
  threshold := 3 / 4
  reset := 0
  reset_lt_threshold := by norm_num

/-- Four equal input steps; the values are drive levels rather than currents. -/
def sampleInputs : List ℚ := [1, 1, 1, 1]

theorem sample_spikeTrace :
    Neurons.LIF.spikeTrace rationalLIF 0 sampleInputs = [false, true, false, true] := by
  norm_num [Neurons.LIF.spikeTrace, Neurons.LIF.fires, Neurons.LIF.step,
    Neurons.Leaky.step, rationalLIF, sampleInputs]

theorem sample_final_voltage : Neurons.LIF.run rationalLIF 0 sampleInputs = 0 := by
  norm_num [Neurons.LIF.run, Neurons.LIF.step, Neurons.Leaky.step, rationalLIF, sampleInputs]

theorem sample_system_trace :
    (Neurons.LIF.toSystem rationalLIF).trace (0, false) sampleInputs =
      [false, false, true, false, true] := by
  rw [Neurons.LIF.toSystem_trace, sample_spikeTrace]

/-- The initial event is caller-supplied and is not another generated spike. -/
theorem sample_system_trace_initial_true :
    (Neurons.LIF.toSystem rationalLIF).trace (0, true) sampleInputs =
      [true, false, true, false, true] := by
  rw [Neurons.LIF.toSystem_trace, sample_spikeTrace]

/-- Exactly two of the four generated events are spikes. -/
theorem sample_spike_count :
    (Neurons.LIF.spikeTrace rationalLIF 0 sampleInputs).count true = 2 := by
  rw [sample_spikeTrace]
  decide

end LeanNeuro.Examples
