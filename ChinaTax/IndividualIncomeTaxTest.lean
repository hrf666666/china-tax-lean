import ChinaTax.IndividualIncomeTax
import Mathlib.Tactic.NormNum

open ChinaTax

def salaryItem : IncomeItem :=
  { category := .salary, gross := 100000, date := 20260101, domesticSource := true }

def propertyItem : IncomeItem :=
  { category := .propertyLease, gross := 50000, date := 20260101, domesticSource := true }

example : comprehensiveGross [salaryItem, propertyItem] = 100000 := by
  norm_num [comprehensiveGross, salaryItem, propertyItem, isComprehensive]

example :
    specialAdditionalDeductionEligible
      { socialInsurance := 10000, housingFund := 10000, childrenEducation := 12000,
        elderCare := 0, infantCare := 0, continuingEducation := 0, housingInterestOrRent := 0,
        seriousMedical := 0, evidenceComplete := true, overlapFree := true } := by
  simp [specialAdditionalDeductionEligible, allDeductionAmountsNonneg]

example :
    specialAdditionalDeductionEligible
      { socialInsurance := 10000, housingFund := 10000, childrenEducation := 12000,
        elderCare := 0, infantCare := 0, continuingEducation := 0, housingInterestOrRent := 0,
        seriousMedical := 0, evidenceComplete := false, overlapFree := true } = False := by
  simp [specialAdditionalDeductionEligible, allDeductionAmountsNonneg]

example :
    annualComprehensiveTaxableBase [salaryItem]
      { socialInsurance := 10000, housingFund := 10000, childrenEducation := 0,
        elderCare := 0, infantCare := 0, continuingEducation := 0, housingInterestOrRent := 0,
        seriousMedical := 0, evidenceComplete := true, overlapFree := true } 0 = 20000 := by
  norm_num [annualComprehensiveTaxableBase, comprehensiveGross, salaryItem,
    specialAdditionalDeductions, specialAdditionalDeductionEligible, socialAndHousingDeduction,
    pitAnnualStandardDeduction, isComprehensive]

example :
    monthlyCumulativeWithholding 100000 12 0 0 = 1480 := by
  norm_num [monthlyCumulativeWithholding, pitTax, cumulativeTaxableBase]

example : annualSettlement 1480 1000 = { prepaid := 1000, liability := 1480, refund := 0, additional := 480 } := by
  norm_num [annualSettlement]

