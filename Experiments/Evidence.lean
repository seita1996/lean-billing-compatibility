import Experiments.Regression

open Billing

#eval IO.println s!"representative cases: {Cases.representative.length}; boundary cases: {Cases.boundaries.length}"
#eval IO.println s!"mutation boundary mismatches (case, Original, mutation): {repr Regression.boundaryMismatches}"
#eval IO.println s!"witness bills (Original, mutation, repaired): {repr (Original.bill Regression.witness,
  Regression.bill (FreePlanOnly.migrate Regression.witness), FreePlanOnly.bill (FreePlanOnly.migrate Regression.witness))}"

-- 乱数のシードを固定して得た二つの反例を、Lean のカーネルによる計算で再確認する。
example :
    Regression.bill (FreePlanOnly.migrate ⟨.basic, 1, 101⟩) ≠ Original.bill ⟨.basic, 1, 101⟩ := by decide

example :
    Regression.bill (FreePlanOnly.migrate ⟨.pro, 1, 251⟩) ≠ Original.bill ⟨.pro, 1, 251⟩ := by decide
