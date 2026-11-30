import ChinaTax.OtherTaxes
import Mathlib.Tactic.NormNum

open ChinaTax

example : taxKinds.length = 18 := by
  norm_num [taxKinds]

example : taxKinds.Nodup := by
  decide

example : TaxKind.customs ∈ taxKinds := by
  simp [taxKinds]

example : consumptionTax 1000 ((10 : ℚ) / 100) = 100 := by
  norm_num [consumptionTax]

example : customsDuty 10000 ((5 : ℚ) / 100) = 500 := by
  norm_num [customsDuty]

example : stampTax 200000 ((1 : ℚ) / 1000) = 200 := by
  norm_num [stampTax]

example : propertyTax 1000000 ((12 : ℚ) / 1000) = 12000 := by
  norm_num [propertyTax]

example : landValueAddedTax 1000000 600000 ((30 : ℚ) / 100) = 120000 := by
  norm_num [landValueAddedTax]

example : deedTax 500000 ((3 : ℚ) / 100) = 15000 := by
  norm_num [deedTax]

example : vehiclePurchaseTax 200000 ((10 : ℚ) / 100) = 20000 := by
  norm_num [vehiclePurchaseTax]

