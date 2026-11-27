import Mathlib

/-!
# China tax calculation core

This file formalizes a deliberately small, exact-arithmetic core for three
mainland China tax computations: VAT, annual comprehensive individual income
tax, and enterprise income tax. Amounts are rational numbers so that the
machine-checked identities do not hide a rounding policy.

The legal mapping and the out-of-scope parts (deduction eligibility,
preferential policies, loss carry-forwards, invoice rounding, filing and
collection procedures) are documented separately.
-/
namespace GlobalLightfieldTheory

abbrev TaxAmount := ℚ

/-! ## Value-added tax -/

def vatRate13 : TaxAmount := (13 : ℚ) / 100
def vatRate9 : TaxAmount := (9 : ℚ) / 100
def vatRate6 : TaxAmount := (6 : ℚ) / 100
def smallScaleVatRate3 : TaxAmount := (3 : ℚ) / 100

/-- Output VAT for a tax-exclusive sales amount. -/
def vatOutput (netSales rate : TaxAmount) : TaxAmount := netSales * rate

/-- Tax-inclusive amount corresponding to a tax-exclusive amount. -/
def vatInclusive (netSales rate : TaxAmount) : TaxAmount :=
  netSales + vatOutput netSales rate

/-- Recover the tax-exclusive amount from an inclusive amount. -/
def vatNetFromInclusive (gross rate : TaxAmount) : TaxAmount :=
  gross / (1 + rate)

/-- VAT contained in a tax-inclusive amount. -/
def vatFromInclusive (gross rate : TaxAmount) : TaxAmount :=
  gross - vatNetFromInclusive gross rate

theorem vatNetFromInclusive_vatInclusive (netSales rate : TaxAmount)
    (h : 1 + rate ≠ 0) :
    vatNetFromInclusive (vatInclusive netSales rate) rate = netSales := by
  unfold vatNetFromInclusive vatInclusive vatOutput
  field_simp [h]

theorem vatFromInclusive_vatInclusive (netSales rate : TaxAmount)
    (h : 1 + rate ≠ 0) :
    vatFromInclusive (vatInclusive netSales rate) rate = vatOutput netSales rate := by
  unfold vatFromInclusive vatNetFromInclusive vatInclusive vatOutput
  field_simp [h]
  ring

/-- VAT due after an input credit is applied; a negative balance is not payable. -/
def vatPayable (outputTax inputCredit : TaxAmount) : TaxAmount :=
  max (outputTax - inputCredit) 0

/-- Input VAT left to carry forward when credits exceed output VAT. -/
def vatCarryForward (outputTax inputCredit : TaxAmount) : TaxAmount :=
  max (inputCredit - outputTax) 0

def generalVatPayable (netSales rate inputCredit : TaxAmount) : TaxAmount :=
  vatPayable (vatOutput netSales rate) inputCredit

def generalVatCarryForward (netSales rate inputCredit : TaxAmount) : TaxAmount :=
  vatCarryForward (vatOutput netSales rate) inputCredit

/-- Simplified-method VAT for a tax-exclusive sales amount. -/
def simplifiedVatPayable (netSales levyRate : TaxAmount) : TaxAmount :=
  netSales * levyRate

theorem vat_settlement_difference (outputTax inputCredit : TaxAmount) :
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

/-- Annual standard deduction for comprehensive income. -/
def pitAnnualStandardDeduction : TaxAmount := 60000

/-- Taxable annual comprehensive income after the standard deduction and
other deductions supplied by the caller. -/
def annualTaxableBase (income otherDeductions : TaxAmount) : TaxAmount :=
  max (income - pitAnnualStandardDeduction - otherDeductions) 0

/-- Annual comprehensive-income schedule with the statutory quick deductions.

The input is already the taxable base. Eligibility of income and deductions
is intentionally kept outside this arithmetic kernel.
-/
def pitTax (taxable : TaxAmount) : TaxAmount :=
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

def pitTaxDue (income otherDeductions : TaxAmount) : TaxAmount :=
  pitTax (annualTaxableBase income otherDeductions)

theorem annualTaxableBase_nonneg (income otherDeductions : TaxAmount) :
    0 ≤ annualTaxableBase income otherDeductions := by
  exact le_max_right _ _

theorem pitTax_zero_of_nonpos {taxable : TaxAmount} (h : taxable ≤ 0) :
    pitTax taxable = 0 := by
  simp [pitTax, max_eq_right h]

theorem pitTaxDue_zero_of_base_nonpos {income otherDeductions : TaxAmount}
    (h : income - pitAnnualStandardDeduction - otherDeductions ≤ 0) :
    pitTaxDue income otherDeductions = 0 := by
  unfold pitTaxDue annualTaxableBase
  rw [max_eq_right h]
  exact pitTax_zero_of_nonpos le_rfl

/-! ## Enterprise income tax -/

/-- Statutory standard enterprise income-tax rate used by this core. -/
def corporateIncomeTaxRate : TaxAmount := (25 : ℚ) / 100

/-- Taxable profit after deductible costs; losses are floored for this period.
-/
def corporateTaxableProfit (revenue deductibleCosts : TaxAmount) : TaxAmount :=
  max (revenue - deductibleCosts) 0

def corporateIncomeTaxDue (revenue deductibleCosts : TaxAmount) : TaxAmount :=
  corporateTaxableProfit revenue deductibleCosts * corporateIncomeTaxRate

theorem corporateIncomeTaxDue_zero_of_no_profit
    {revenue deductibleCosts : TaxAmount} (h : revenue ≤ deductibleCosts) :
    corporateIncomeTaxDue revenue deductibleCosts = 0 := by
  simp only [corporateIncomeTaxDue, corporateTaxableProfit]
  rw [max_eq_right (by linarith)]
  norm_num [corporateIncomeTaxRate]

end GlobalLightfieldTheory
