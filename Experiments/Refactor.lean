import Billing

namespace Billing.Refactor

def billPaid (terms : Tariff) (usage discount : Nat) : Nat :=
  usage * terms.rate + terms.base - discount

def bill : V2.Input → Nat := V2.billWith billPaid

theorem bill_unchanged (x : V2.Input) : bill x = V2.bill x := by
  cases x with
  | mk plan usage discount =>
    cases plan with
    | free => rfl
    | paid plan =>
      simp [bill, V2.bill, V2.billWith, billPaid, V2.billPaid, Nat.add_comm]

theorem bill_compatible : V2.Compatible bill :=
  fun x => (bill_unchanged (V2.migrate x)).trans (V2.bill_compatible x)

theorem bill_spec (x : V2.Input) : V2.Spec x (bill x) := by
  rw [bill_unchanged]
  exact V2.bill_spec x

end Billing.Refactor
