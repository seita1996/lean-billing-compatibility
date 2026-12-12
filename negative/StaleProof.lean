import Experiments.Refactor

-- This is the old proof term from V2.bill_compatible, applied after refactoring.
example : Billing.V2.Compatible Billing.Refactor.bill :=
  fun _ => rfl
