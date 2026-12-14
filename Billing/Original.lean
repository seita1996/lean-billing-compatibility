import Lean

namespace Billing

-- 月額基本料金 base は円、単価 rate は円／件。利用量は月ごとに集計する。
structure Tariff where
  base : Nat
  rate : Nat

/-- 自然数の引き算を使わず、割引を足し戻す場合と全額割引の場合に分けて請求額を定める。 -/
def PaidSpec (subtotal discount amount : Nat) : Prop :=
  (discount ≤ subtotal → amount + discount = subtotal) ∧
  (subtotal < discount → amount = 0)

theorem paidSpec_sub (subtotal discount : Nat) :
    PaidSpec subtotal discount (subtotal - discount) := by
  unfold PaidSpec
  omega

namespace Original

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

-- 小計 S(u) = 基本料金 + 単価 × 利用量 u。割引額を d とすると請求額は max(0, S(u) − d)。
-- Nat の減算は差が負になると 0 を返す。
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

end Original
end Billing
