import Billing.Original

namespace Billing.PriceRevision

-- 同じプランでも、既存契約には旧料金（legacy）、新規契約には新料金（current）を使う。
inductive Schedule where
  | legacy
  | current
  deriving DecidableEq, Repr

inductive Plan where
  | free
  | paid (plan : Original.Plan) (schedule : Schedule)
  deriving DecidableEq, Repr

structure Input where
  plan : Plan
  usage : Nat
  discount : Nat
  deriving Repr

def tariff : Schedule → Original.Plan → Tariff
  | .legacy, plan => Original.tariff plan
  | .current, .basic => ⟨120, 3⟩
  | .current, .pro => ⟨300, 5⟩

def subtotal (plan : Original.Plan) (schedule : Schedule) (usage : Nat) : Nat :=
  let terms := tariff schedule plan
  terms.base + usage * terms.rate

def bill (x : Input) : Nat :=
  match x.plan with
  | .free => 0
  | .paid plan schedule => subtotal plan schedule x.usage - x.discount

/-- 入力に記録された料金表を使う。既存契約に旧料金が割り当てられたかは、この条件からは分からない。 -/
def Spec (x : Input) (amount : Nat) : Prop :=
  match x.plan with
  | .free => amount = 0
  | .paid plan schedule => PaidSpec (subtotal plan schedule x.usage) x.discount amount

theorem bill_spec (x : Input) : Spec x (bill x) := by
  rcases x with ⟨plan, usage, discount⟩
  cases plan with
  | free => rfl
  | paid plan schedule => exact paidSpec_sub _ _

theorem current_subtotal_gt (plan : Original.Plan) (usage : Nat) :
    subtotal plan .legacy usage < subtotal plan .current usage := by
  cases plan <;> simp only [subtotal, tariff, Original.tariff] <;> omega

def newPaidInput (plan : Original.Plan) (usage discount : Nat) : Input :=
  ⟨.paid plan .current, usage, discount⟩

def migrate (x : Original.Input) : Input :=
  ⟨.paid x.plan .legacy, x.usage, x.discount⟩

-- 請求関数を固定し、移行方法 move を変える。ここで比較するのは移行直後の請求額だけ。
def Compatible (move : Original.Input → Input) : Prop :=
  ∀ x : Original.Input, bill (move x) = Original.bill x

theorem migrate_compatible : Compatible migrate :=
  fun _ => rfl

-- どの移行結果にも bill_spec を適用できる。移行方法が誤っていてもこの定理は成り立つ。
theorem migrated_bill_spec (move : Original.Input → Input) (x : Original.Input) :
    Spec (move x) (bill (move x)) :=
  bill_spec (move x)

end Billing.PriceRevision
