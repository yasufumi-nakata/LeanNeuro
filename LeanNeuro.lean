/-
Copyright (c) 2026 Yasufumi Nakata.
SPDX-License-Identifier: Apache-2.0
-/

import LeanNeuro.Dynamics.Discrete
import LeanNeuro.Emulation.Exact
import LeanNeuro.Emulation.Approximate
import LeanNeuro.Observation.Identifiability
import LeanNeuro.Neurons.Leaky
import LeanNeuro.Neurons.LIF
import LeanNeuro.Neurons.System
import LeanNeuro.Examples.Basic

/-!
# LeanNeuro

Reusable definitions and checked, model-relative results for neuroscience.
The initial library concerns discrete systems, leaky neurons, observable
emulation, and limits of exact reconstruction. See `docs/` for assumptions.
-/
