import Experiments.Refactor

-- 加算順を変えた関数に変更前の証明を適用し、意図どおり型エラーになるかを調べる。
example : Billing.FreePlanOnly.Compatible Billing.Refactor.bill :=
  fun _ => rfl
