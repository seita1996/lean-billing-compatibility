import Experiments.Regression

open Billing

#eval IO.println s!"representative cases: {Cases.representative.length}; boundary cases: {Cases.boundaries.length}"
#eval IO.println s!"mutation boundary mismatches (case, V1, mutation): {repr Regression.boundaryMismatches}"
#eval IO.println s!"witness bills (V1, mutation, repaired): {repr (V1.bill Regression.witness,
  Regression.bill (V2.migrate Regression.witness), V2.bill (V2.migrate Regression.witness))}"

-- Replay both inputs reported by the fixed-seed Plausible runs by kernel reduction.
example :
    Regression.bill (V2.migrate ⟨.basic, 1, 101⟩) ≠ V1.bill ⟨.basic, 1, 101⟩ := by decide

example :
    Regression.bill (V2.migrate ⟨.pro, 1, 251⟩) ≠ V1.bill ⟨.pro, 1, 251⟩ := by decide
