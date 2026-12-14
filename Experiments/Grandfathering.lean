import Billing.Cases
import Billing.PriceRevision

namespace Billing.Grandfathering

/-- 意図的な誤移行。既存契約に新規契約用の料金表を割り当てる。 -/
def migrateWrong (x : Original.Input) : PriceRevision.Input :=
  PriceRevision.newPaidInput x.plan x.usage x.discount

-- 旧料金なら 100 + 2 × 3 − 20 = 86 円、新料金なら 120 + 3 × 3 − 20 = 109 円。
def witness : Original.Input := ⟨.basic, 3, 20⟩

theorem witness_fails : PriceRevision.bill (migrateWrong witness) ≠ Original.bill witness := by decide

theorem wrong_incompatible : ¬ PriceRevision.Compatible migrateWrong :=
  fun h => witness_fails (h witness)

-- 割引の事後条件は全入力で成立するが、旧版との一致には反例がある。
theorem wrong_bill_spec_and_incompatible :
    (∀ x : Original.Input, PriceRevision.Spec (migrateWrong x) (PriceRevision.bill (migrateWrong x))) ∧
    ¬ PriceRevision.Compatible migrateWrong :=
  ⟨PriceRevision.migrated_bill_spec migrateWrong, wrong_incompatible⟩

-- 両プランの代表例と境界値で、あらかじめ手計算した旧料金の期待額と比べる。
def legacyCases := Cases.representative ++ Cases.boundaries

#guard legacyCases.length == 11
#guard legacyCases.all (fun c => PriceRevision.bill (PriceRevision.migrate c.input) == c.expected)
#guard legacyCases.all (fun c => PriceRevision.bill (migrateWrong c.input) != c.expected)
#guard PriceRevision.bill (PriceRevision.migrate witness) == 86
#guard PriceRevision.bill (migrateWrong witness) == 109

-- 新規契約の料金と無料プランは、旧版との比較とは別に期待額を指定して確かめる。
#guard PriceRevision.bill (PriceRevision.newPaidInput .basic 3 20) == 109
#guard PriceRevision.bill (PriceRevision.newPaidInput .pro 4 50) == 270
#guard PriceRevision.bill (PriceRevision.newPaidInput .basic 3 128) == 1
#guard PriceRevision.bill (PriceRevision.newPaidInput .basic 3 129) == 0
#guard PriceRevision.bill (PriceRevision.newPaidInput .basic 3 130) == 0
#guard PriceRevision.bill ⟨.free, 42, 0⟩ == 0
#guard PriceRevision.bill ⟨.free, 0, 1000⟩ == 0

#eval IO.println s!"Legacy fixed expected bills: {legacyCases.length} passed"
#eval IO.println s!"Wrong migration: {(legacyCases.filter
    (fun c => PriceRevision.bill (migrateWrong c.input) != c.expected)).length}/{legacyCases.length} legacy cases mismatch"
#eval IO.println s!"Witness bills (Original, PriceRevision correct migration, PriceRevision wrong migration): {repr (Original.bill witness,
  PriceRevision.bill (PriceRevision.migrate witness), PriceRevision.bill (migrateWrong witness))}"

#print axioms PriceRevision.bill_spec
#print axioms PriceRevision.current_subtotal_gt
#print axioms PriceRevision.migrate_compatible
#print axioms PriceRevision.migrated_bill_spec
#print axioms witness_fails
#print axioms wrong_incompatible
#print axioms wrong_bill_spec_and_incompatible

end Billing.Grandfathering
