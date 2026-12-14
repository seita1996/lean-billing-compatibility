import Experiments.UsageChange

namespace Billing.PriceRevision

-- プラン、料金表、割引額、今月の利用量を直接比較する。
def PreservesContract (move : Original.Input → Input) : Prop :=
  ∀ x, (move x).plan = x.plan ∧
       (move x).schedule = .legacy ∧
       (move x).discount = x.discount ∧
       (move x).usage = x.usage

theorem migrate_preserves : PreservesContract migrate :=
  fun _ => ⟨rfl, rfl, rfl, rfl⟩

theorem amounts {move : Original.Input → Input} (h : PreservesContract move) :
    Compatible move ∧ CompatibleAfterUsageChange move := by
  -- 入力の全フィールドが一致するので、任意の move の結果を migrate の結果に書き換えられる。
  have eq (x : Original.Input) : move x = migrate x := by
    obtain ⟨hp, hs, hd, hu⟩ := h x
    cases he : move x with
    | mk p sch u d =>
      rw [he] at hp hs hd hu
      simp only at hp hs hd hu
      rw [hp, hs, hd, hu]
      rfl
  exact ⟨fun x => by rw [eq]; rfl, fun x u => by rw [eq]; rfl⟩

theorem new_contract (p : Original.Plan) (u d : Nat) :
    newContract p u d = ⟨p, .current, u, d⟩ := rfl

-- 請求額が 0 円のときだけ、利用量の記録を失う誤移行を再現する。
def eraseUsage (x : Original.Input) : Input :=
  { migrate x with usage := if Original.bill x = 0 then 0 else x.usage }

theorem amounts_do_not_imply_preservation :
    Compatible eraseUsage ∧ CompatibleAfterUsageChange eraseUsage ∧
    ¬ PreservesContract eraseUsage := by
  -- 上書き後の一致は定義を展開すれば分かる。残るのは移行直後の一致と、保存に対する反例。
  refine ⟨?_, fun _ _ => rfl, ?_⟩
  · intro x
    change Original.subtotal x.plan (if Original.bill x = 0 then 0 else x.usage) -
      x.discount = Original.bill x
    -- 旧請求額が 0 円なら、件数を減らしても小計は割引額以下。それ以外は件数を変えない。
    split
    · unfold Original.bill Original.subtotal at *
      simp only [Nat.zero_mul, Nat.add_zero] at *
      omega
    · rfl
  · intro h
    have bad : (0 : Nat) = 3 := (h ⟨.basic, 3, 106⟩).2.2.2
    contradiction

-- 今月は全額割引で利用実績の消失が隠れ、翌月は件数の上書きで差が消える。
private def covered : Original.Input := ⟨.basic, 3, 106⟩
#guard (eraseUsage covered).usage == 0
#guard Original.bill covered == 0
#guard bill (eraseUsage covered) == 0
#guard Original.bill { covered with usage := 4 } == 2
#guard bill { eraseUsage covered with usage := 4 } == 2

#print axioms migrate_preserves
#print axioms amounts
#print axioms new_contract
#print axioms amounts_do_not_imply_preservation

end Billing.PriceRevision
