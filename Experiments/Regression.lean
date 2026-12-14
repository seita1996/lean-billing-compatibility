import Billing

namespace Billing.Regression

/-- 意図的な誤り。基本料金から先に割引を引き、負になるときは 0 にしてから従量料金を足す。 -/
def billPaid (terms : Tariff) (usage discount : Nat) : Nat :=
  terms.base - discount + usage * terms.rate

def bill : FreePlanOnly.Input → Nat := FreePlanOnly.billWith billPaid

theorem bill_free : FreePlanOnly.FreeZero bill :=
  fun _ _ => rfl

theorem bill_without_discount : FreePlanOnly.WithoutDiscount bill :=
  fun _ _ => rfl

theorem discount_monotone : FreePlanOnly.DiscountMonotone bill := by
  intro plan usage low high h
  cases plan with
  | free => exact Nat.le_refl 0
  | paid plan =>
    let terms := Original.tariff plan
    change terms.base - high + usage * terms.rate ≤ terms.base - low + usage * terms.rate
    omega

-- 正しい計算は 106 − 101 = 5 円。誤った計算では max(0, 100 − 101) + 6 = 6 円。
def witness : Original.Input := ⟨.basic, 3, 101⟩

theorem witness_fails : bill (FreePlanOnly.migrate witness) ≠ Original.bill witness := by decide

theorem incompatible : ¬ FreePlanOnly.Compatible bill :=
  fun h => witness_fails (h witness)

theorem violates_paid_spec : ¬ FreePlanOnly.Spec (FreePlanOnly.migrate witness) (bill (FreePlanOnly.migrate witness)) := by
  intro h
  have hAddition := h.1 (by decide)
  change 107 = 106 at hAddition
  contradiction

/-- 旧料金では「利用量 > 0 かつ 割引額 > 基本料金」が不一致の必要十分条件。ここでは一致条件を証明する。 -/
theorem agrees_iff (x : Original.Input) :
    bill (FreePlanOnly.migrate x) = Original.bill x ↔
      x.discount ≤ (Original.tariff x.plan).base ∨ x.usage = 0 := by
  rcases x with ⟨plan, usage, discount⟩
  cases plan <;>
    simp only [bill, FreePlanOnly.billWith, FreePlanOnly.migrate, billPaid, Original.bill, Original.subtotal, Original.tariff] <;>
    omega

#guard Checks.agreesOn bill Cases.representative
#guard !Checks.agreesOn bill Cases.boundaries

def boundaryMismatches : List (String × Nat × Nat) :=
  Cases.boundaries.filterMap fun c =>
    let old := Original.bill c.input
    let new := bill (FreePlanOnly.migrate c.input)
    if old == new then none else some (c.name, old, new)

end Billing.Regression
