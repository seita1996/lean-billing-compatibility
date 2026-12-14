import Experiments.Grandfathering

namespace Billing.PriceRevision

-- 移行時の件数 u で差額 Δ = 新小計(u) − 旧小計(u) を一度だけ求め、毎月の割引額に加える。
-- 新小計(u) − (割引額 + Δ) = 旧小計(u) − 割引額。件数が変わっても Δ は更新しない。
def compensate (x : Original.Input) : Input :=
  let extra := subtotal x.plan .current x.usage - Original.subtotal x.plan x.usage
  ⟨x.plan, .current, x.usage, x.discount + extra⟩

theorem compensate_compatible : Compatible compensate := by
  intro x
  have h : Original.subtotal x.plan x.usage < subtotal x.plan .current x.usage :=
    current_subtotal_gt x.plan x.usage
  change subtotal x.plan .current x.usage -
    (x.discount + (subtotal x.plan .current x.usage - Original.subtotal x.plan x.usage))
    = Original.subtotal x.plan x.usage - x.discount
  omega

theorem compensate_changes_schedule (x : Original.Input) :
    (compensate x).schedule ≠ (migrate x).schedule := by
  simp [compensate, migrate]

end Billing.PriceRevision

open Billing Grandfathering
#eval (Original.bill witness, PriceRevision.bill (PriceRevision.migrate witness),
  PriceRevision.bill (migrateWrong witness), PriceRevision.bill (PriceRevision.compensate witness))
-- 移行後に 4 件へ更新すると割引額は 43 円のまま。4 件で移行し直すと 44 円になる。
#guard PriceRevision.bill { PriceRevision.migrate witness with usage := 4 } == 88
#guard PriceRevision.bill { PriceRevision.compensate witness with usage := 4 } == 89
#guard PriceRevision.bill (PriceRevision.compensate { witness with usage := 4 }) == 88

#print axioms PriceRevision.compensate_compatible
#print axioms PriceRevision.compensate_changes_schedule
