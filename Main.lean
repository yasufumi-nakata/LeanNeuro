/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Examples.Basic

/-- Run the same exact rational definitions used by the checked example. -/
def main : IO Unit := do
  let p := LeanNeuro.Examples.rationalLIF
  let inputs := LeanNeuro.Examples.sampleInputs
  IO.println "LeanNeuro 0.1.0 — discrete, normalized LIF example"
  IO.println "Exact rational arithmetic; illustrative parameters, no biological calibration."
  IO.println "decay = 1/2, threshold = 3/4, reset = 0, initial voltage = 0"
  IO.println "step | drive | pre-reset voltage | spike | post-reset voltage"
  let mut voltage : ℚ := 0
  let mut index : Nat := 0
  for drive in inputs do
    index := index + 1
    let pre := LeanNeuro.Neurons.Leaky.step p.membrane voltage drive
    let spike := LeanNeuro.Neurons.LIF.fires p voltage drive
    voltage := LeanNeuro.Neurons.LIF.step p voltage drive
    IO.println s!"{index} | {drive} | {pre} | {spike} | {voltage}"
  IO.println s!"spike_trace = {LeanNeuro.Neurons.LIF.spikeTrace p 0 inputs}"
  IO.println s!"generated_spike_count = {(LeanNeuro.Neurons.LIF.spikeTrace p 0 inputs).count true}"
  IO.println s!"system_trace = {(LeanNeuro.Neurons.LIF.toSystem p).trace (0, false) inputs}"
  IO.println "system_trace includes the caller-supplied initial event flag."
  IO.println s!"final_voltage = {voltage}"
