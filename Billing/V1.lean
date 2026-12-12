import Lean

namespace Billing

structure Tariff where
  base : Nat
  rate : Nat

/-- A postcondition phrased without truncated subtraction. -/
def PaidSpec (subtotal discount amount : Nat) : Prop :=
  (discount ≤ subtotal → amount + discount = subtotal) ∧
  (subtotal < discount → amount = 0)

theorem paidSpec_sub (subtotal discount : Nat) :
    PaidSpec subtotal discount (subtotal - discount) := by
  unfold PaidSpec
  omega

namespace V1

inductive Plan where
  | basic
  | pro
  deriving DecidableEq, Repr

structure Input where
  plan : Plan
  usage : Nat
  discount : Nat
  deriving Repr

def tariff : Plan → Tariff
  | .basic => ⟨100, 2⟩
  | .pro => ⟨250, 4⟩

def subtotal (plan : Plan) (usage : Nat) : Nat :=
  let terms := tariff plan
  terms.base + usage * terms.rate

def bill (x : Input) : Nat :=
  subtotal x.plan x.usage - x.discount

def Spec (x : Input) (amount : Nat) : Prop :=
  PaidSpec (subtotal x.plan x.usage) x.discount amount

theorem bill_spec (x : Input) : Spec x (bill x) :=
  paidSpec_sub _ _

theorem bill_nonnegative (x : Input) : 0 ≤ bill x :=
  Nat.zero_le _

theorem bill_without_discount (plan : Plan) (usage : Nat) :
    bill ⟨plan, usage, 0⟩ = subtotal plan usage :=
  Nat.sub_zero _

theorem discount_monotone (plan : Plan) (usage low high : Nat) (h : low ≤ high) :
    bill ⟨plan, usage, high⟩ ≤ bill ⟨plan, usage, low⟩ := by
  change subtotal plan usage - high ≤ subtotal plan usage - low
  omega

end V1
end Billing
