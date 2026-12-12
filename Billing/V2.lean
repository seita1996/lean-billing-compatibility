import Billing.V1

namespace Billing.V2

inductive Plan where
  | free
  | paid (plan : V1.Plan)
  deriving DecidableEq, Repr

structure Input where
  plan : Plan
  usage : Nat
  discount : Nat
  deriving Repr

def migrate (x : V1.Input) : Input :=
  ⟨.paid x.plan, x.usage, x.discount⟩

def billPaid (terms : Tariff) (usage discount : Nat) : Nat :=
  terms.base + usage * terms.rate - discount

/-- The dispatcher is shared so the experiment changes only paid arithmetic. -/
def billWith (paidBill : Tariff → Nat → Nat → Nat) (x : Input) : Nat :=
  match x.plan with
  | .free => 0
  | .paid plan => paidBill (V1.tariff plan) x.usage x.discount

def bill : Input → Nat := billWith billPaid

def Spec (x : Input) (amount : Nat) : Prop :=
  match x.plan with
  | .free => amount = 0
  | .paid plan => PaidSpec (V1.subtotal plan x.usage) x.discount amount

def FreeZero (candidate : Input → Nat) : Prop :=
  ∀ usage discount, candidate ⟨.free, usage, discount⟩ = 0

def WithoutDiscount (candidate : Input → Nat) : Prop :=
  ∀ plan usage, candidate ⟨.paid plan, usage, 0⟩ = V1.subtotal plan usage

def DiscountMonotone (candidate : Input → Nat) : Prop :=
  ∀ plan usage low high, low ≤ high →
    candidate ⟨plan, usage, high⟩ ≤ candidate ⟨plan, usage, low⟩

abbrev Compatible (candidate : Input → Nat) : Prop :=
  ∀ x : V1.Input, candidate (migrate x) = V1.bill x

theorem bill_compatible : Compatible bill :=
  fun _ => rfl

/-- A full single-version paid specification already determines legacy bills. -/
theorem compatible_of_spec (candidate : Input → Nat)
    (h : ∀ x, Spec x (candidate x)) : Compatible candidate := by
  intro x
  have newSpec : PaidSpec (V1.subtotal x.plan x.usage) x.discount (candidate (migrate x)) :=
    h (migrate x)
  have oldSpec := V1.bill_spec x
  change PaidSpec (V1.subtotal x.plan x.usage) x.discount (V1.bill x) at oldSpec
  by_cases fits : x.discount ≤ V1.subtotal x.plan x.usage
  · have newTotal := newSpec.1 fits
    have oldTotal := oldSpec.1 fits
    omega
  · have excess : V1.subtotal x.plan x.usage < x.discount := Nat.lt_of_not_ge fits
    exact (newSpec.2 excess).trans (oldSpec.2 excess).symm

theorem bill_spec (x : Input) : Spec x (bill x) := by
  cases x with
  | mk plan usage discount =>
    cases plan with
    | free => rfl
    | paid plan => exact V1.bill_spec ⟨plan, usage, discount⟩

theorem bill_free : FreeZero bill :=
  fun _ _ => rfl

theorem bill_without_discount : WithoutDiscount bill :=
  V1.bill_without_discount

theorem discount_monotone : DiscountMonotone bill := by
  intro plan usage low high h
  cases plan with
  | free => exact Nat.le_refl 0
  | paid plan => exact V1.discount_monotone plan usage low high h

end Billing.V2
