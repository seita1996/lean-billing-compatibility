import Experiments.Grandfathering

namespace Billing.V3

def compensate (x : V1.Input) : Input :=
  let extra := subtotal x.plan .current x.usage - V1.subtotal x.plan x.usage
  ⟨.paid x.plan .current, x.usage, x.discount + extra⟩

theorem compensate_compatible : Compatible compensate := by
  intro x
  have h : V1.subtotal x.plan x.usage < subtotal x.plan .current x.usage :=
    current_subtotal_gt x.plan x.usage
  change subtotal x.plan .current x.usage -
    (x.discount + (subtotal x.plan .current x.usage - V1.subtotal x.plan x.usage))
    = V1.subtotal x.plan x.usage - x.discount
  omega

theorem compensate_changes_plan (x : V1.Input) :
    (compensate x).plan ≠ (migrate x).plan := by
  simp [compensate, migrate]

end Billing.V3

open Billing Grandfathering
#eval (V1.bill witness, V3.bill (V3.migrate witness),
  V3.bill (migrateWrong witness), V3.bill (V3.compensate witness))
#guard V3.bill { V3.migrate witness with usage := 4 } == 88
#guard V3.bill { V3.compensate witness with usage := 4 } == 89
#guard V3.bill (V3.compensate { witness with usage := 4 }) == 88

#print axioms V3.compensate_compatible
#print axioms V3.compensate_changes_plan
