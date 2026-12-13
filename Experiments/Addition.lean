import Experiments.ContractPreservation

namespace Billing.V3

def CompatibleAfterAddition (move : V1.Input → Input) : Prop :=
  ∀ (x : V1.Input) (k : Nat),
    bill { move x with usage := (move x).usage + k } =
      V1.bill { x with usage := x.usage + k }

theorem recoverTerms (move : V1.Input → Input)
    (h : CompatibleAfterUsageChange move) (x : V1.Input) :
    (move x).plan = .paid x.plan .legacy ∧ (move x).discount = x.discount := by
  -- At both n and n + 1, any paid plan exceeds both discounts.
  let n := x.discount + (move x).discount
  have ha := h x n
  have hb := h x (n + 1)
  dsimp [n] at ha hb
  cases he : move x with
  | mk p u d =>
    rw [he] at ha hb
    cases p with
    | free =>
      cases hx : x.plan <;> simp_all only [bill, V1.bill, V1.subtotal, V1.tariff] <;> omega
    | paid plan sch =>
      cases hx : x.plan <;> cases plan <;> cases sch <;>
        simp_all only [bill, subtotal, tariff, V1.bill, V1.subtotal, V1.tariff,
          Plan.paid.injEq, reduceCtorEq, true_and, and_true] <;> omega

theorem preservation_iff (move : V1.Input → Input) :
    PreservesContract move ↔
      CompatibleAfterUsageChange move ∧ CompatibleAfterAddition move := by
  constructor
  · intro h
    refine ⟨(amounts h).2, ?_⟩
    intro x k
    rw [(h x).2.2]
    exact (amounts h).2 x (x.usage + k)
  · rintro ⟨replace, add⟩ x
    obtain ⟨hp, hd⟩ := recoverTerms move replace x
    refine ⟨hp, hd, ?_⟩
    -- Adding the discount in units suffices to make both bills positive.
    have h := add x x.discount
    simp only [bill, hp, hd, V1.bill, subtotal, tariff, V1.subtotal] at h
    cases hx : x.plan <;> simp only [hx, V1.tariff] at h <;> omega

private def sample : V1.Input := ⟨.basic, 3, 106⟩
#guard V1.bill { sample with usage := sample.usage + 1 } == 2
#guard bill { eraseUsage sample with usage := (eraseUsage sample).usage + 1 } == 0

#print axioms recoverTerms
#print axioms preservation_iff

-- One extra report and one extra unit of discount cancel until usage is replaced.
def shiftUsage (x : V1.Input) : Input :=
  ⟨.paid x.plan .legacy, x.usage + 1, x.discount + (V1.tariff x.plan).rate⟩

theorem addition_does_not_imply_replacement :
    CompatibleAfterAddition shiftUsage ∧ ¬ CompatibleAfterUsageChange shiftUsage := by
  constructor
  · rintro ⟨plan, usage, discount⟩ k
    cases plan <;>
      simp only [bill, subtotal, tariff, shiftUsage, V1.bill, V1.subtotal, V1.tariff] <;>
      omega
  · intro h
    have bad : (86 : Nat) = 88 := h Grandfathering.witness 4
    contradiction

private def shifted := shiftUsage Grandfathering.witness
#guard bill shifted == 86
#guard bill { shifted with usage := shifted.usage + 1 } == 88
#guard bill { shifted with usage := 4 } == 86
#guard V1.bill { Grandfathering.witness with usage := 4 } == 88

#print axioms addition_does_not_imply_replacement

end Billing.V3
