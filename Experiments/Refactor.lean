import Billing

namespace Billing.Refactor

-- 小計の足し算の左右だけを入れ替える。加算の交換則で同額と示せるが、定義の展開だけでは足りない。
def billPaid (terms : Tariff) (usage discount : Nat) : Nat :=
  usage * terms.rate + terms.base - discount

def bill : FreePlanOnly.Input → Nat := FreePlanOnly.billWith billPaid

theorem bill_unchanged (x : FreePlanOnly.Input) : bill x = FreePlanOnly.bill x := by
  cases x with
  | mk plan usage discount =>
    cases plan with
    | free => rfl
    | paid plan =>
      simp [bill, FreePlanOnly.bill, FreePlanOnly.billWith, billPaid, FreePlanOnly.billPaid, Nat.add_comm]

theorem bill_compatible : FreePlanOnly.Compatible bill :=
  fun x => (bill_unchanged (FreePlanOnly.migrate x)).trans (FreePlanOnly.bill_compatible x)

theorem bill_spec (x : FreePlanOnly.Input) : FreePlanOnly.Spec x (bill x) := by
  rw [bill_unchanged]
  exact FreePlanOnly.bill_spec x

end Billing.Refactor
