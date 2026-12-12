import Billing.Cases
import Billing.V3

namespace Billing.Grandfathering

/-- Intentional regression: send an existing customer through new-contract pricing. -/
def migrateWrong (x : V1.Input) : V3.Input :=
  V3.newPaidInput x.plan x.usage x.discount

def witness : V1.Input := ⟨.basic, 3, 20⟩

theorem witness_fails : V3.bill (migrateWrong witness) ≠ V1.bill witness := by decide

theorem wrong_incompatible : ¬ V3.Compatible migrateWrong :=
  fun h => witness_fails (h witness)

theorem wrong_bill_spec_and_incompatible :
    (∀ x : V1.Input, V3.Spec (migrateWrong x) (V3.bill (migrateWrong x))) ∧
    ¬ V3.Compatible migrateWrong :=
  ⟨V3.migrated_bill_spec migrateWrong, wrong_incompatible⟩

-- Reuse the fixed business expectations for both plans and all legacy boundaries.
def legacyCases := Cases.representative ++ Cases.boundaries

#guard legacyCases.length == 11
#guard legacyCases.all (fun c => V3.bill (V3.migrate c.input) == c.expected)
#guard legacyCases.all (fun c => V3.bill (migrateWrong c.input) != c.expected)
#guard V3.bill (V3.migrate witness) == 86
#guard V3.bill (migrateWrong witness) == 109

-- Fixed business expectations for current contracts and the Free branch.
#guard V3.bill (V3.newPaidInput .basic 3 20) == 109
#guard V3.bill (V3.newPaidInput .pro 4 50) == 270
#guard V3.bill (V3.newPaidInput .basic 3 128) == 1
#guard V3.bill (V3.newPaidInput .basic 3 129) == 0
#guard V3.bill (V3.newPaidInput .basic 3 130) == 0
#guard V3.bill ⟨.free, 42, 0⟩ == 0
#guard V3.bill ⟨.free, 0, 1000⟩ == 0

#eval IO.println s!"Legacy fixed expected bills: {legacyCases.length} passed"
#eval IO.println s!"Wrong migration: {(legacyCases.filter
    (fun c => V3.bill (migrateWrong c.input) != c.expected)).length}/{legacyCases.length} legacy cases mismatch"
#eval IO.println s!"Witness bills (V1, V3 correct migration, V3 wrong migration): {repr (V1.bill witness,
  V3.bill (V3.migrate witness), V3.bill (migrateWrong witness))}"

#print axioms V3.bill_spec
#print axioms V3.current_subtotal_gt
#print axioms V3.migrate_compatible
#print axioms V3.migrated_bill_spec
#print axioms witness_fails
#print axioms wrong_incompatible
#print axioms wrong_bill_spec_and_incompatible

end Billing.Grandfathering
