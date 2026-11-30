import ChinaTax.TaxCore

namespace ChinaTax

structure EnterpriseFacts where
  resident : Bool
  revenue : Amount
  deductibleCosts : Amount
  employeeCount : Nat
  assetValue : Amount

def smallLowProfitEligible (facts : EnterpriseFacts)
    (incomeLimit assetLimit : Amount) (employeeLimit : Nat) : Prop :=
  facts.resident = true ∧
    facts.revenue ≤ incomeLimit ∧
    facts.assetValue ≤ assetLimit ∧
    facts.employeeCount ≤ employeeLimit

def researchSuperDeduction (expense multiplier : Amount) (evidenceComplete : Bool) : Amount :=
  if evidenceComplete = true then expense * multiplier else 0

def enterpriseTaxableIncome (facts : EnterpriseFacts)
    (researchDeduction lossUsed : Amount) : Amount :=
  max (facts.revenue - facts.deductibleCosts - researchDeduction - lossUsed) 0

def enterpriseIncomeTaxDue (facts : EnterpriseFacts)
    (researchDeduction lossUsed rate : Amount) : Amount :=
  enterpriseTaxableIncome facts researchDeduction lossUsed * rate

def lossCarryForwardStep (loss profit : Amount) : Amount :=
  if profit ≥ 0 then max (loss - profit) 0 else loss + (-profit)

def lossCarryForward (initialLoss : Amount) : List Amount → Amount
  | [] => initialLoss
  | profit :: rest => lossCarryForward (lossCarryForwardStep initialLoss profit) rest

structure AssetTaxBasis where
  acquisitionCost : Amount
  taxBasis : Amount
  usefulLife : Nat
  residualValue : Amount

def straightLineAnnualDeduction (asset : AssetTaxBasis) : Amount :=
  if asset.usefulLife = 0 then 0
  else max (asset.taxBasis - asset.residualValue) 0 / asset.usefulLife

theorem lossCarryForward_nonneg (initialLoss : Amount) (profits : List Amount)
    (h : 0 ≤ initialLoss) :
    0 ≤ lossCarryForward initialLoss profits := by
  induction profits generalizing initialLoss with
  | nil => exact h
  | cons profit rest ih =>
    apply ih
    by_cases hp : profit ≥ 0
    · simp [lossCarryForwardStep, hp]
    · simp [lossCarryForwardStep, hp]
      linarith

end ChinaTax
