import Billing

namespace Billing.Regression

/-- Intentional mutation: clamp the base before adding metered usage. -/
def billPaid (terms : Tariff) (usage discount : Nat) : Nat :=
  terms.base - discount + usage * terms.rate

def bill : V2.Input → Nat := V2.billWith billPaid

theorem bill_free : V2.FreeZero bill :=
  fun _ _ => rfl

theorem bill_without_discount : V2.WithoutDiscount bill :=
  fun _ _ => rfl

theorem discount_monotone : V2.DiscountMonotone bill := by
  intro plan usage low high h
  cases plan with
  | free => exact Nat.le_refl 0
  | paid plan =>
    let terms := V1.tariff plan
    change terms.base - high + usage * terms.rate ≤ terms.base - low + usage * terms.rate
    omega

def witness : V1.Input := ⟨.basic, 3, 101⟩

theorem witness_fails : bill (V2.migrate witness) ≠ V1.bill witness := by decide

theorem incompatible : ¬ V2.Compatible bill :=
  fun h => witness_fails (h witness)

theorem violates_paid_spec : ¬ V2.Spec (V2.migrate witness) (bill (V2.migrate witness)) := by
  intro h
  have hAddition := h.1 (by decide)
  change 107 = 106 at hAddition
  contradiction

/-- On the two legacy tariffs, a mismatch requires positive usage and an excess discount. -/
theorem agrees_iff (x : V1.Input) :
    bill (V2.migrate x) = V1.bill x ↔
      x.discount ≤ (V1.tariff x.plan).base ∨ x.usage = 0 := by
  rcases x with ⟨plan, usage, discount⟩
  cases plan <;>
    simp only [bill, V2.billWith, V2.migrate, billPaid, V1.bill, V1.subtotal, V1.tariff] <;>
    omega

#guard Checks.agreesOn bill Cases.representative
#guard !Checks.agreesOn bill Cases.boundaries

def boundaryMismatches : List (String × Nat × Nat) :=
  Cases.boundaries.filterMap fun c =>
    let old := V1.bill c.input
    let new := bill (V2.migrate c.input)
    if old == new then none else some (c.name, old, new)

end Billing.Regression
