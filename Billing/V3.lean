import Billing.V1

namespace Billing.V3

inductive Schedule where
  | legacy
  | current
  deriving DecidableEq, Repr

inductive Plan where
  | free
  | paid (plan : V1.Plan) (schedule : Schedule)
  deriving DecidableEq, Repr

structure Input where
  plan : Plan
  usage : Nat
  discount : Nat
  deriving Repr

def tariff : Schedule → V1.Plan → Tariff
  | .legacy, plan => V1.tariff plan
  | .current, .basic => ⟨120, 3⟩
  | .current, .pro => ⟨300, 5⟩

def subtotal (plan : V1.Plan) (schedule : Schedule) (usage : Nat) : Nat :=
  let terms := tariff schedule plan
  terms.base + usage * terms.rate

def bill (x : Input) : Nat :=
  match x.plan with
  | .free => 0
  | .paid plan schedule => subtotal plan schedule x.usage - x.discount

/-- A bill must honor the tariff schedule recorded in the input contract. -/
def Spec (x : Input) (amount : Nat) : Prop :=
  match x.plan with
  | .free => amount = 0
  | .paid plan schedule => PaidSpec (subtotal plan schedule x.usage) x.discount amount

theorem bill_spec (x : Input) : Spec x (bill x) := by
  rcases x with ⟨plan, usage, discount⟩
  cases plan with
  | free => rfl
  | paid plan schedule => exact paidSpec_sub _ _

theorem current_subtotal_gt (plan : V1.Plan) (usage : Nat) :
    subtotal plan .legacy usage < subtotal plan .current usage := by
  cases plan <;> simp only [subtotal, tariff, V1.tariff] <;> omega

def newPaidInput (plan : V1.Plan) (usage discount : Nat) : Input :=
  ⟨.paid plan .current, usage, discount⟩

def migrate (x : V1.Input) : Input :=
  ⟨.paid x.plan .legacy, x.usage, x.discount⟩

def Compatible (move : V1.Input → Input) : Prop :=
  ∀ x : V1.Input, bill (move x) = V1.bill x

theorem migrate_compatible : Compatible migrate :=
  fun _ => rfl

theorem migrated_bill_spec (move : V1.Input → Input) (x : V1.Input) :
    Spec (move x) (bill (move x)) :=
  bill_spec (move x)

end Billing.V3
