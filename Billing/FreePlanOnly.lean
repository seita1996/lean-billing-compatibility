import Billing.Original

namespace Billing.FreePlanOnly

inductive Plan where
  | free
  | paid (plan : Original.Plan)
  deriving DecidableEq, Repr

structure Input where
  plan : Plan
  usage : Nat
  discount : Nat
  deriving Repr

-- 旧版の全契約を有料プランとして移す。無料プランに対応する旧契約はない。
def migrate (x : Original.Input) : Input :=
  ⟨.paid x.plan, x.usage, x.discount⟩

def billPaid (terms : Tariff) (usage discount : Nat) : Nat :=
  terms.base + usage * terms.rate - discount

/-- 無料と有料の分岐を共通にして、有料プランの計算だけを差し替える。 -/
def billWith (paidBill : Tariff → Nat → Nat → Nat) (x : Input) : Nat :=
  match x.plan with
  | .free => 0
  | .paid plan => paidBill (Original.tariff plan) x.usage x.discount

def bill : Input → Nat := billWith billPaid

def Spec (x : Input) (amount : Nat) : Prop :=
  match x.plan with
  | .free => amount = 0
  | .paid plan => PaidSpec (Original.subtotal plan x.usage) x.discount amount

def FreeZero (candidate : Input → Nat) : Prop :=
  ∀ usage discount, candidate ⟨.free, usage, discount⟩ = 0

def WithoutDiscount (candidate : Input → Nat) : Prop :=
  ∀ plan usage, candidate ⟨.paid plan, usage, 0⟩ = Original.subtotal plan usage

def DiscountMonotone (candidate : Input → Nat) : Prop :=
  ∀ plan usage low high, low ≤ high →
    candidate ⟨plan, usage, high⟩ ≤ candidate ⟨plan, usage, low⟩

-- 移行方法を固定し、請求関数 candidate を変えて調べる。料金改定の実験では逆に移行方法を変える。
abbrev Compatible (candidate : Input → Nat) : Prop :=
  ∀ x : Original.Input, candidate (migrate x) = Original.bill x

theorem bill_compatible : Compatible bill :=
  fun _ => rfl

/-- 移行前後で小計と割引額が同じなら、事後条件を満たす請求額は一つに決まる。 -/
theorem compatible_of_spec (candidate : Input → Nat)
    (h : ∀ x, Spec x (candidate x)) : Compatible candidate := by
  intro x
  have newSpec : PaidSpec (Original.subtotal x.plan x.usage) x.discount (candidate (migrate x)) :=
    h (migrate x)
  have oldSpec := Original.bill_spec x
  change PaidSpec (Original.subtotal x.plan x.usage) x.discount (Original.bill x) at oldSpec
  -- 小計を S、割引額を d とする。d ≤ S なら両方の請求額に d を足すと S になる。
  -- d > S なら、事後条件の後半から両方とも 0 になる。
  by_cases fits : x.discount ≤ Original.subtotal x.plan x.usage
  · have newTotal := newSpec.1 fits
    have oldTotal := oldSpec.1 fits
    omega
  · have excess : Original.subtotal x.plan x.usage < x.discount := Nat.lt_of_not_ge fits
    exact (newSpec.2 excess).trans (oldSpec.2 excess).symm

theorem bill_spec (x : Input) : Spec x (bill x) := by
  cases x with
  | mk plan usage discount =>
    cases plan with
    | free => rfl
    | paid plan => exact Original.bill_spec ⟨plan, usage, discount⟩

theorem bill_free : FreeZero bill :=
  fun _ _ => rfl

theorem bill_without_discount : WithoutDiscount bill :=
  Original.bill_without_discount

theorem discount_monotone : DiscountMonotone bill := by
  intro plan usage low high h
  cases plan with
  | free => exact Nat.le_refl 0
  | paid plan => exact Original.discount_monotone plan usage low high h

end Billing.FreePlanOnly
