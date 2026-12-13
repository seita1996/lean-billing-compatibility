import Experiments.UsageChange

namespace Billing.V3

def PreservesContract (move : V1.Input → Input) : Prop :=
  ∀ x, (move x).plan = .paid x.plan .legacy ∧
       (move x).discount = x.discount ∧
       (move x).usage = x.usage

theorem migrate_preserves : PreservesContract migrate :=
  fun _ => ⟨rfl, rfl, rfl⟩

theorem amounts {move : V1.Input → Input} (h : PreservesContract move) :
    Compatible move ∧ CompatibleAfterUsageChange move := by
  have eq (x : V1.Input) : move x = migrate x := by
    obtain ⟨hp, hd, hu⟩ := h x
    cases he : move x with
    | mk p u d =>
      rw [he] at hp hd hu
      simp only at hp hd hu
      rw [hp, hd, hu]
      rfl
  exact ⟨fun x => by rw [eq]; rfl, fun x u => by rw [eq]; rfl⟩

theorem new_paid (p : V1.Plan) (u d : Nat) :
    newPaidInput p u d = ⟨.paid p .current, u, d⟩ := rfl

def eraseUsage (x : V1.Input) : Input :=
  { migrate x with usage := if V1.bill x = 0 then 0 else x.usage }

theorem amounts_do_not_imply_preservation :
    Compatible eraseUsage ∧ CompatibleAfterUsageChange eraseUsage ∧
    ¬ PreservesContract eraseUsage := by
  refine ⟨?_, fun _ _ => rfl, ?_⟩
  · intro x
    change V1.subtotal x.plan (if V1.bill x = 0 then 0 else x.usage) -
      x.discount = V1.bill x
    split
    · unfold V1.bill V1.subtotal at *
      simp only [Nat.zero_mul, Nat.add_zero] at *
      omega
    · rfl
  · intro h
    have bad : (0 : Nat) = 3 := (h ⟨.basic, 3, 106⟩).2.2
    contradiction

-- A fully discounted month hides a lost usage count. The next month overwrites it.
private def covered : V1.Input := ⟨.basic, 3, 106⟩
#guard (eraseUsage covered).usage == 0
#guard V1.bill covered == 0
#guard bill (eraseUsage covered) == 0
#guard V1.bill { covered with usage := 4 } == 2
#guard bill { eraseUsage covered with usage := 4 } == 2

#print axioms migrate_preserves
#print axioms amounts
#print axioms new_paid
#print axioms amounts_do_not_imply_preservation

end Billing.V3
