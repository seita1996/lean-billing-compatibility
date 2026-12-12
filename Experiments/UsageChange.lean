import Experiments.Compensation

namespace Billing.V3

-- Migrate once, then replace only the usage on both sides.
def CompatibleAfterUsageChange (move : V1.Input → Input) : Prop :=
  ∀ (x : V1.Input) (usage : Nat),
    bill { move x with usage := usage } =
      V1.bill { x with usage := usage }

theorem migrate_after_usage : CompatibleAfterUsageChange migrate :=
  fun _ _ => rfl

open Grandfathering

theorem wrong_fails_after_usage :
    ¬ CompatibleAfterUsageChange migrateWrong := by
  intro h
  have mismatch :
      bill { migrateWrong witness with usage := 4 } ≠
        V1.bill { witness with usage := 4 } := by decide
  exact mismatch (h witness 4)

theorem compensate_fails_after_usage :
    ¬ CompatibleAfterUsageChange compensate := by
  intro h
  have mismatch :
      bill { compensate witness with usage := 4 } ≠
        V1.bill { witness with usage := 4 } := by decide
  exact mismatch (h witness 4)

#guard V1.bill { witness with usage := 4 } == 88
#guard bill { migrateWrong witness with usage := 4 } == 112

#print axioms migrate_after_usage
#print axioms wrong_fails_after_usage
#print axioms compensate_fails_after_usage

end Billing.V3
