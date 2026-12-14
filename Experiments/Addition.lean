import Experiments.ContractPreservation

namespace Billing.PriceRevision

-- 同月中に k 件追加する。移行後は記録された件数に足すので、移行時の誤りが残る。
def CompatibleAfterAddition (move : Original.Input → Input) : Prop :=
  ∀ (x : Original.Input) (k : Nat),
    bill { move x with usage := (move x).usage + k } =
      Original.bill { x with usage := x.usage + k }

-- 上書き後の請求額を B(u) とする。全額割引の範囲を抜ければ B(n + 1) − B(n) は単価。
-- 単価は 2、3、4、5 円とすべて異なるので料金表が決まり、小計(n) − B(n) から割引額も分かる。
theorem recoverTerms (move : Original.Input → Input)
    (h : CompatibleAfterUsageChange move) (x : Original.Input) :
    (move x).plan = .paid x.plan .legacy ∧ (move x).discount = x.discount := by
  -- 新旧の割引額の和を件数 n とする。基本料金が正で単価が 1 円以上なので、
  -- n 件でも n + 1 件でも、どの有料プランの小計も両方の割引額を超える。
  let n := x.discount + (move x).discount
  have ha := h x n
  have hb := h x (n + 1)
  dsimp [n] at ha hb
  cases he : move x with
  | mk p u d =>
    rw [he] at ha hb
    cases p with
    | free =>
      cases hx : x.plan <;> simp_all only [bill, Original.bill, Original.subtotal, Original.tariff] <;> omega
    | paid plan sch =>
      cases hx : x.plan <;> cases plan <;> cases sch <;>
        simp_all only [bill, subtotal, tariff, Original.bill, Original.subtotal, Original.tariff,
          Plan.paid.injEq, reduceCtorEq, true_and, and_true] <;> omega

theorem preservation_iff (move : Original.Input → Input) :
    PreservesContract move ↔
      CompatibleAfterUsageChange move ∧ CompatibleAfterAddition move := by
  constructor
  -- 順方向。移行時の利用量が同じなら、k 件の加算は両方を元の件数 + k に上書きするのと同じ。
  · intro h
    refine ⟨(amounts h).2, ?_⟩
    intro x k
    rw [(h x).2.2]
    exact (amounts h).2 x (x.usage + k)
  -- 逆方向。上書きで契約条件を特定してから、加算で元の件数の一致を示す。
  · rintro ⟨replace, add⟩ x
    obtain ⟨hp, hd⟩ := recoverTerms move replace x
    refine ⟨hp, hd, ?_⟩
    -- 共通の割引額 d 円に対し、両方に d 件を加えると請求額が正になる。
    -- 単価 r > 0 なので r × (旧件数 + d) = r × (新件数 + d) から元の件数も一致する。
    have h := add x x.discount
    simp only [bill, hp, hd, Original.bill, subtotal, tariff, Original.subtotal] at h
    cases hx : x.plan <;> simp only [hx, Original.tariff] at h <;> omega

private def sample : Original.Input := ⟨.basic, 3, 106⟩
#guard Original.bill { sample with usage := sample.usage + 1 } == 2
#guard bill { eraseUsage sample with usage := (eraseUsage sample).usage + 1 } == 0

#print axioms recoverTerms
#print axioms preservation_iff

-- 利用量を 1 件増やし、単価 1 件分を割引に加える。加算後も両者は相殺し、上書きすると割引の差だけが残る。
def shiftUsage (x : Original.Input) : Input :=
  ⟨.paid x.plan .legacy, x.usage + 1, x.discount + (Original.tariff x.plan).rate⟩

theorem addition_does_not_imply_replacement :
    CompatibleAfterAddition shiftUsage ∧ ¬ CompatibleAfterUsageChange shiftUsage := by
  constructor
  · rintro ⟨plan, usage, discount⟩ k
    cases plan <;>
      simp only [bill, subtotal, tariff, shiftUsage, Original.bill, Original.subtotal, Original.tariff] <;>
      omega
  · intro h
    have bad : (86 : Nat) = 88 := h Grandfathering.witness 4
    contradiction

private def shifted := shiftUsage Grandfathering.witness
#guard bill shifted == 86
#guard bill { shifted with usage := shifted.usage + 1 } == 88
#guard bill { shifted with usage := 4 } == 86
#guard Original.bill { Grandfathering.witness with usage := 4 } == 88

#print axioms addition_does_not_imply_replacement

end Billing.PriceRevision
