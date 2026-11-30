/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import Mathlib.Algebra.Order.Ring.Abs
import Mathlib.Tactic.Ring

/-!
# A normalized discrete leaky accumulator

The update is `decay * voltage + (1 - decay) * drive`, with
`0 ≤ decay ≤ 1`. Voltage and drive use the same normalized units. The drive
is an equilibrium-potential input, not an unscaled injected current.

These results describe this discrete recurrence. They do not establish an
approximation error to a continuous membrane equation. In particular, the
error identities below apply before thresholding and reset; they must not be
used as global contraction claims about a spiking neuron.
-/

namespace LeanNeuro.Neurons

/-- Parameters of a convex, discrete leaky update. The same definition works
over the rationals (executable examples) and the reals (mathematical models). -/
structure LeakyParams (α : Type*) [CommRing α] [LinearOrder α] where
  decay : α
  decay_nonneg : 0 ≤ decay
  decay_le_one : decay ≤ 1

namespace Leaky

variable {α : Type*} [CommRing α] [LinearOrder α]

/-- One update, with the input applied before the new voltage is returned. -/
def step (p : LeakyParams α) (voltage drive : α) : α :=
  p.decay * voltage + (1 - p.decay) * drive

/-- Process a finite input list in chronological order. -/
def run (p : LeakyParams α) : α → List α → α
  | voltage, [] => voltage
  | voltage, drive :: inputs => run p (step p voltage drive) inputs

@[simp] theorem run_nil (p : LeakyParams α) (voltage : α) :
    run p voltage [] = voltage := rfl

@[simp] theorem run_cons (p : LeakyParams α) (voltage drive : α) (inputs : List α) :
    run p voltage (drive :: inputs) = run p (step p voltage drive) inputs := rfl

/-- Constant voltage equal to the drive is a fixed point of the passive update. -/
@[simp] theorem step_self (p : LeakyParams α) (voltage : α) :
    step p voltage voltage = voltage := by
  unfold step
  ring

variable [IsStrictOrderedRing α]

/-- A lower bound shared by voltage and drive is preserved. -/
theorem le_step (p : LeakyParams α) {lower voltage drive : α}
    (hv : lower ≤ voltage) (hu : lower ≤ drive) :
    lower ≤ step p voltage drive := by
  have h₁ := mul_le_mul_of_nonneg_left hv p.decay_nonneg
  have h₂ := mul_le_mul_of_nonneg_left hu (sub_nonneg.mpr p.decay_le_one)
  calc
    lower = p.decay * lower + (1 - p.decay) * lower := by ring
    _ ≤ step p voltage drive := add_le_add h₁ h₂

/-- An upper bound shared by voltage and drive is preserved. -/
theorem step_le (p : LeakyParams α) {upper voltage drive : α}
    (hv : voltage ≤ upper) (hu : drive ≤ upper) :
    step p voltage drive ≤ upper := by
  have h₁ := mul_le_mul_of_nonneg_left hv p.decay_nonneg
  have h₂ := mul_le_mul_of_nonneg_left hu (sub_nonneg.mpr p.decay_le_one)
  calc
    step p voltage drive ≤ p.decay * upper + (1 - p.decay) * upper :=
      add_le_add h₁ h₂
    _ = upper := by ring

/-- A closed interval is invariant when every drive stays inside it. -/
theorem step_bounds (p : LeakyParams α) {lower upper voltage drive : α}
    (hv : lower ≤ voltage ∧ voltage ≤ upper)
    (hu : lower ≤ drive ∧ drive ≤ upper) :
    lower ≤ step p voltage drive ∧ step p voltage drive ≤ upper :=
  ⟨le_step p hv.1 hu.1, step_le p hv.2 hu.2⟩

/-- The interval invariant extends to any finite sequence of bounded drives. -/
theorem run_bounds (p : LeakyParams α) {lower upper voltage : α} (inputs : List α)
    (hv : lower ≤ voltage ∧ voltage ≤ upper)
    (hu : ∀ drive ∈ inputs, lower ≤ drive ∧ drive ≤ upper) :
    lower ≤ run p voltage inputs ∧ run p voltage inputs ≤ upper := by
  induction inputs generalizing voltage with
  | nil => exact hv
  | cons drive inputs ih =>
      apply ih
      · exact step_bounds p hv (hu drive (by simp))
      · intro input hinput
        exact hu input (by simp only [List.mem_cons]; exact Or.inr hinput)

omit [IsStrictOrderedRing α] in
/-- Under the same input, one passive update scales the signed difference. -/
theorem step_sub_step (p : LeakyParams α) (voltage other drive : α) :
    step p voltage drive - step p other drive = p.decay * (voltage - other) := by
  unfold step
  ring

/-- The corresponding absolute-error identity for one passive update. -/
theorem abs_step_sub_step (p : LeakyParams α) (voltage other drive : α) :
    |step p voltage drive - step p other drive| = p.decay * |voltage - other| := by
  rw [step_sub_step, abs_mul, abs_of_nonneg p.decay_nonneg]

/-- Under identical drives, the passive recurrence cannot increase distance. -/
theorem abs_step_sub_step_le (p : LeakyParams α) (voltage other drive : α) :
    |step p voltage drive - step p other drive| ≤ |voltage - other| := by
  rw [abs_step_sub_step]
  exact mul_le_of_le_one_left (abs_nonneg _) p.decay_le_one

omit [IsStrictOrderedRing α] in
/-- Exact finite-horizon error propagation for the passive recurrence. -/
theorem run_sub_run (p : LeakyParams α) (voltage other : α) (inputs : List α) :
    run p voltage inputs - run p other inputs =
      p.decay ^ inputs.length * (voltage - other) := by
  induction inputs generalizing voltage other with
  | nil => simp
  | cons drive inputs ih =>
      simp only [run_cons, List.length_cons]
      rw [ih, step_sub_step, pow_succ]
      ring

/-- Exact absolute error after a shared finite input sequence. For `decay < 1`
this gives geometric decay; `decay = 1` is deliberately allowed and gives no decay. -/
theorem abs_run_sub_run (p : LeakyParams α) (voltage other : α) (inputs : List α) :
    |run p voltage inputs - run p other inputs| =
      p.decay ^ inputs.length * |voltage - other| := by
  rw [run_sub_run, abs_mul, abs_of_nonneg (pow_nonneg p.decay_nonneg _)]

end Leaky
end LeanNeuro.Neurons
