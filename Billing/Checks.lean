import Billing.Cases
import Billing.FreePlanOnly

namespace Billing.Checks

-- 指定した例に限って新旧を比較する。全入力での一致は FreePlanOnly.Compatible で表す。
def agreesOn (candidate : FreePlanOnly.Input → Nat) (cases : List Cases.Case) : Bool :=
  cases.all (fun c => candidate (FreePlanOnly.migrate c.input) == Original.bill c.input)

#guard agreesOn FreePlanOnly.bill Cases.representative
#guard agreesOn FreePlanOnly.bill Cases.boundaries
#guard FreePlanOnly.bill ⟨.free, 42, 0⟩ == 0
#guard FreePlanOnly.bill ⟨.free, 0, 1000⟩ == 0

end Billing.Checks
