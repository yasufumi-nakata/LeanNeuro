/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Neurons.LIF
import Mathlib.Data.Rat.Defs
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum

/-!
# Regression examples for the neuron model

These kernel-checked examples cover equality at the threshold, event timing,
the passive error identity, and the failure of a global nonexpansiveness
claim after threshold/reset. Rational arithmetic is exact.
-/

namespace LeanNeuroTests.Neurons

open LeanNeuro.Neurons

def halfLeak : LeakyParams ℚ where
  decay := 1 / 2
  decay_nonneg := by norm_num
  decay_le_one := by norm_num

def exampleLIF : LIFParams ℚ where
  membrane := halfLeak
  threshold := 3 / 4
  reset := 0
  reset_lt_threshold := by norm_num

/-- The second and fourth inputs reach threshold exactly and generate events. -/
theorem rational_spike_trace :
    LIF.spikeTrace exampleLIF 0 [1, 1, 1, 1] = [false, true, false, true] := by
  norm_num [LIF.spikeTrace, LIF.fires, LIF.step, Leaky.step, exampleLIF, halfLeak]

theorem threshold_equality_fires : LIF.fires exampleLIF (1 / 2) 1 = true := by
  norm_num [LIF.fires, Leaky.step, exampleLIF, halfLeak]

theorem threshold_equality_resets : LIF.step exampleLIF (1 / 2) 1 = 0 := by
  norm_num [LIF.step, Leaky.step, exampleLIF, halfLeak]

theorem passive_difference_after_four_inputs :
    Leaky.run halfLeak 1 [1, 1, 1, 1] - Leaky.run halfLeak 0 [1, 1, 1, 1] = 1 / 16 := by
  rw [Leaky.run_sub_run]
  norm_num [halfLeak]

/-- Nearby subthreshold states on opposite sides of a threshold crossing may
become farther apart. The passive contraction theorem cannot be reused here. -/
theorem reset_can_increase_distance :
    |LIF.step exampleLIF (49 / 100) 1 - LIF.step exampleLIF (51 / 100) 1| >
      |(49 / 100 : ℚ) - 51 / 100| := by
  norm_num [LIF.step, Leaky.step, exampleLIF, halfLeak]

/-- The same definitions and theorem also instantiate over the real numbers. -/
noncomputable def realHalfLeak : LeakyParams ℝ where
  decay := 1 / 2
  decay_nonneg := by norm_num
  decay_le_one := by norm_num

theorem real_passive_difference (voltage other drive : ℝ) :
    |Leaky.step realHalfLeak voltage drive - Leaky.step realHalfLeak other drive| =
      (1 / 2 : ℝ) * |voltage - other| :=
  Leaky.abs_step_sub_step realHalfLeak voltage other drive

end LeanNeuroTests.Neurons
