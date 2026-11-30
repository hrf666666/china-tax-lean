import ChinaTax.EnterpriseIncomeTax
import Mathlib.Tactic.NormNum

open ChinaTax

def standardFacts : EnterpriseFacts :=
  { resident := true, revenue := 1000000, deductibleCosts := 600000,
    employeeCount := 20, assetValue := 10000000 }

example : enterpriseTaxableIncome standardFacts 0 0 = 400000 := by
  norm_num [enterpriseTaxableIncome, standardFacts]

example : enterpriseIncomeTaxDue standardFacts 0 0 ((25 : ℚ) / 100) = 100000 := by
  norm_num [enterpriseIncomeTaxDue, enterpriseTaxableIncome, standardFacts]

example :
    smallLowProfitEligible standardFacts 3000000 50000000 100 := by
  norm_num [smallLowProfitEligible, standardFacts]

example :
    researchSuperDeduction 100000 ((100 : ℚ) / 100) true = 100000 := by
  norm_num [researchSuperDeduction]

example :
    researchSuperDeduction 100000 ((100 : ℚ) / 100) false = 0 := by
  norm_num [researchSuperDeduction]

example : lossCarryForward 50000 [20000, 40000] = 0 := by
  norm_num [lossCarryForward, lossCarryForwardStep]

example : lossCarryForward 50000 [20000] = 30000 := by
  norm_num [lossCarryForward, lossCarryForwardStep]

example :
    straightLineAnnualDeduction
      { acquisitionCost := 1000000, taxBasis := 900000, usefulLife := 9, residualValue := 0 } = 100000 := by
  norm_num [straightLineAnnualDeduction]

