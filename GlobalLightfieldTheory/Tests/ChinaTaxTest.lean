import GlobalLightfieldTheory.ChinaTax
import Mathlib.Tactic.NormNum

open GlobalLightfieldTheory

example : vatInclusive 100 (13 / 100 : ℚ) = 113 := by
  norm_num [vatInclusive, vatOutput]

example : vatNetFromInclusive 113 (13 / 100 : ℚ) = 100 := by
  norm_num [vatNetFromInclusive]

example : generalVatPayable 1000 (13 / 100 : ℚ) 65 = 65 := by
  norm_num [generalVatPayable, vatOutput, vatPayable]

example : generalVatPayable 100 (13 / 100 : ℚ) 150 = 0 := by
  norm_num [generalVatPayable, vatOutput, vatPayable]

example : generalVatCarryForward 100 (13 / 100 : ℚ) 150 = 137 := by
  norm_num [generalVatCarryForward, vatOutput, vatCarryForward]

example : simplifiedVatPayable 10000 (3 / 100 : ℚ) = 300 := by
  norm_num [simplifiedVatPayable]

example : pitTaxDue 60000 0 = 0 := by
  norm_num [pitTaxDue, annualTaxableBase, pitAnnualStandardDeduction, pitTax]

example : pitTax 36000 = 1080 := by
  norm_num [pitTax]

example : pitTaxDue 100000 0 = 1480 := by
  norm_num [pitTaxDue, annualTaxableBase, pitAnnualStandardDeduction, pitTax]

example : pitTaxDue 100000 10000 = 900 := by
  norm_num [pitTaxDue, annualTaxableBase, pitAnnualStandardDeduction, pitTax]

example : corporateIncomeTaxDue 1000000 600000 = 100000 := by
  norm_num [corporateIncomeTaxDue, corporateTaxableProfit, corporateIncomeTaxRate]

example : corporateIncomeTaxDue 500000 700000 = 0 := by
  norm_num [corporateIncomeTaxDue, corporateTaxableProfit, corporateIncomeTaxRate]

example (sales rate : ℚ) (h : 1 + rate ≠ 0) :
    vatNetFromInclusive (vatInclusive sales rate) rate = sales :=
  vatNetFromInclusive_vatInclusive sales rate h

example (outputTax inputCredit : ℚ) :
    vatPayable outputTax inputCredit - vatCarryForward outputTax inputCredit =
      outputTax - inputCredit :=
  vat_settlement_difference outputTax inputCredit
