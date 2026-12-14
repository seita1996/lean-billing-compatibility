import Experiments.Compensation

namespace Billing.PriceRevision

-- 移行は一度だけ行い、新旧の利用量を同じ件数で上書きする。料金表と割引額は更新しない。
def CompatibleAfterUsageChange (move : Original.Input → Input) : Prop :=
  ∀ (x : Original.Input) (usage : Nat),
    bill { move x with usage := usage } =
      Original.bill { x with usage := usage }

theorem migrate_after_usage : CompatibleAfterUsageChange migrate :=
  fun _ _ => rfl

open Grandfathering

theorem wrong_fails_after_usage :
    ¬ CompatibleAfterUsageChange migrateWrong := by
  intro h
  have mismatch :
      bill { migrateWrong witness with usage := 4 } ≠
        Original.bill { witness with usage := 4 } := by decide
  exact mismatch (h witness 4)

-- 3 件で移行し、翌月の利用量を 4 件にすると、旧版は 88 円、差額割引では 89 円。
theorem compensate_fails_after_usage :
    ¬ CompatibleAfterUsageChange compensate := by
  intro h
  have mismatch :
      bill { compensate witness with usage := 4 } ≠
        Original.bill { witness with usage := 4 } := by decide
  exact mismatch (h witness 4)

#guard Original.bill { witness with usage := 4 } == 88
#guard bill { migrateWrong witness with usage := 4 } == 112

#print axioms migrate_after_usage
#print axioms wrong_fails_after_usage
#print axioms compensate_fails_after_usage

end Billing.PriceRevision
