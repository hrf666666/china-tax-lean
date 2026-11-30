import ChinaTax
import Mathlib.Tactic.NormNum

open ChinaTax

example : taxKinds.length = 18 := by
  norm_num [taxKinds]

example : annualComprehensiveTaxDue
    [{ category := .salary, gross := 100000, date := 20260101, domesticSource := true }]
    { socialInsurance := 10000, housingFund := 10000, childrenEducation := 0,
      elderCare := 0, infantCare := 0, continuingEducation := 0, housingInterestOrRent := 0,
      seriousMedical := 0, evidenceComplete := true, overlapFree := true } 0 = 600 := by
  norm_num [annualComprehensiveTaxDue, annualComprehensiveTaxableBase,
    comprehensiveGross, isComprehensive, specialAdditionalDeductions,
    specialAdditionalDeductionEligible, allDeductionAmountsNonneg,
    socialAndHousingDeduction, pitAnnualStandardDeduction, pitTax]

example : enterpriseIncomeTaxDue
    { resident := true, revenue := 1000000, deductibleCosts := 600000,
      employeeCount := 20, assetValue := 10000000 } 0 0 ((25 : ℚ) / 100) = 100000 := by
  norm_num [enterpriseIncomeTaxDue, enterpriseTaxableIncome ]

example : invoiceRoundedGross 100 ((13 : ℚ) / 100) = 11300 := by
  norm_num [invoiceRoundedGross, invoiceGross, invoiceTax, vatOutput, roundFen]

example : advanceFiling .submitted .pay = some .paid := by
  rfl
