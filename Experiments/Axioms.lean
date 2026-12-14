import Experiments.Regression
import Experiments.Refactor

-- 各定理が依存する公理を出力する。再現スクリプト側で定理名と公理の両方を照合する。
#print axioms Billing.paidSpec_sub
#print axioms Billing.Original.bill_spec
#print axioms Billing.Original.bill_nonnegative
#print axioms Billing.Original.bill_without_discount
#print axioms Billing.Original.discount_monotone
#print axioms Billing.FreePlanOnly.bill_compatible
#print axioms Billing.FreePlanOnly.compatible_of_spec
#print axioms Billing.FreePlanOnly.bill_spec
#print axioms Billing.FreePlanOnly.bill_free
#print axioms Billing.FreePlanOnly.bill_without_discount
#print axioms Billing.FreePlanOnly.discount_monotone
#print axioms Billing.Regression.bill_free
#print axioms Billing.Regression.bill_without_discount
#print axioms Billing.Regression.discount_monotone
#print axioms Billing.Regression.witness_fails
#print axioms Billing.Regression.incompatible
#print axioms Billing.Regression.violates_paid_spec
#print axioms Billing.Regression.agrees_iff
#print axioms Billing.Refactor.bill_unchanged
#print axioms Billing.Refactor.bill_compatible
#print axioms Billing.Refactor.bill_spec
