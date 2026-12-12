import Billing.Cases
import Billing.V2

namespace Billing.Checks

def agreesOn (candidate : V2.Input → Nat) (cases : List Cases.Case) : Bool :=
  cases.all (fun c => candidate (V2.migrate c.input) == V1.bill c.input)

#guard agreesOn V2.bill Cases.representative
#guard agreesOn V2.bill Cases.boundaries
#guard V2.bill ⟨.free, 42, 0⟩ == 0
#guard V2.bill ⟨.free, 0, 1000⟩ == 0

end Billing.Checks
