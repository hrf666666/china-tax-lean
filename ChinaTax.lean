import Mathlib

/-!
# Mainland China tax calculation core

This module formalizes a small exact-arithmetic core for VAT, annual
comprehensive individual income tax, and standard enterprise income tax.
Amounts are rationals so that the formulas do not silently choose a
rounding policy.
-/
namespace ChinaTax

abbrev Amount := ℚ

/-! ## Value-added tax -/

def vatRate13 : Amount := (13 : ℚ) / 100
def vatRate9 : Amount := (9 : ℚ) / 100
def vatRate6 : Amount := (6 : ℚ) / 100
def smallScaleVatRate3 : Amount := (3 : ℚ) / 100

def vatOutput (netSales rate : Amount) : Amount := netSales * rate

def vatInclusive (netSales rate : Amount) : Amount :=
  netSales + vatOutput netSales rate

def vatNetFromInclusive (gross rate : Amount) : Amount :=
  gross / (1 + rate)

def vatFromInclusive (gross rate : Amount) : Amount :=
  gross - vatNetFromInclusive gross rate

theorem vatNetFromInclusive_vatInclusive (netSales rate : Amount)
    (h : 1 + rate ≠ 0) :
    vatNetFromInclusive (vatInclusive netSales rate) rate = netSales := by
  unfold vatNetFromInclusive vatInclusive vatOutput
  field_simp [h]

theorem vatFromInclusive_vatInclusive (netSales rate : Amount)
    (h : 1 + rate ≠ 0) :
    vatFromInclusive (vatInclusive netSales rate) rate = vatOutput netSales rate := by
  unfold vatFromInclusive vatNetFromInclusive vatInclusive vatOutput
  field_simp [h]
  ring

def vatPayable (outputTax inputCredit : Amount) : Amount :=
  max (outputTax - inputCredit) 0

def vatCarryForward (outputTax inputCredit : Amount) : Amount :=
  max (inputCredit - outputTax) 0

def generalVatPayable (netSales rate inputCredit : Amount) : Amount :=
  vatPayable (vatOutput netSales rate) inputCredit

def generalVatCarryForward (netSales rate inputCredit : Amount) : Amount :=
  vatCarryForward (vatOutput netSales rate) inputCredit

def simplifiedVatPayable (netSales levyRate : Amount) : Amount :=
  netSales * levyRate

theorem vat_settlement_difference (outputTax inputCredit : Amount) :
    vatPayable outputTax inputCredit - vatCarryForward outputTax inputCredit =
      outputTax - inputCredit := by
  by_cases h : outputTax ≥ inputCredit
  · have h₁ : 0 ≤ outputTax - inputCredit := by linarith
    have h₂ : inputCredit - outputTax ≤ 0 := by linarith
    simp [vatPayable, vatCarryForward, max_eq_left h₁, max_eq_right h₂]
  · have h₁ : outputTax - inputCredit ≤ 0 := by linarith
    have h₂ : 0 ≤ inputCredit - outputTax := by linarith
    simp [vatPayable, vatCarryForward, max_eq_right h₁, max_eq_left h₂]

/-! ## Individual income tax -/

def pitAnnualStandardDeduction : Amount := 60000

def annualTaxableBase (income otherDeductions : Amount) : Amount :=
  max (income - pitAnnualStandardDeduction - otherDeductions) 0

def pitTax (taxable : Amount) : Amount :=
  let base := max taxable 0
  if base ≤ 36000 then
    base * (3 : ℚ) / 100
  else if base ≤ 144000 then
    base * (10 : ℚ) / 100 - 2520
  else if base ≤ 300000 then
    base * (20 : ℚ) / 100 - 16920
  else if base ≤ 420000 then
    base * (25 : ℚ) / 100 - 31920
  else if base ≤ 660000 then
    base * (30 : ℚ) / 100 - 52920
  else if base ≤ 960000 then
    base * (35 : ℚ) / 100 - 85920
  else
    base * (45 : ℚ) / 100 - 181920

def pitTaxDue (income otherDeductions : Amount) : Amount :=
  pitTax (annualTaxableBase income otherDeductions)

theorem annualTaxableBase_nonneg (income otherDeductions : Amount) :
    0 ≤ annualTaxableBase income otherDeductions := by
  exact le_max_right _ _

theorem pitTax_zero_of_nonpos {taxable : Amount} (h : taxable ≤ 0) :
    pitTax taxable = 0 := by
  simp [pitTax, max_eq_right h]

theorem pitTaxDue_zero_of_base_nonpos {income otherDeductions : Amount}
    (h : income - pitAnnualStandardDeduction - otherDeductions ≤ 0) :
    pitTaxDue income otherDeductions = 0 := by
  unfold pitTaxDue annualTaxableBase
  rw [max_eq_right h]
  exact pitTax_zero_of_nonpos le_rfl

/-! ## Enterprise income tax -/

def corporateIncomeTaxRate : Amount := (25 : ℚ) / 100

def corporateTaxableProfit (revenue deductibleCosts : Amount) : Amount :=
  max (revenue - deductibleCosts) 0

def corporateIncomeTaxDue (revenue deductibleCosts : Amount) : Amount :=
  corporateTaxableProfit revenue deductibleCosts * corporateIncomeTaxRate

theorem corporateIncomeTaxDue_zero_of_no_profit
    {revenue deductibleCosts : Amount} (h : revenue ≤ deductibleCosts) :
    corporateIncomeTaxDue revenue deductibleCosts = 0 := by
  simp only [corporateIncomeTaxDue, corporateTaxableProfit]
  rw [max_eq_right (by linarith)]
  norm_num [corporateIncomeTaxRate]

end ChinaTax
