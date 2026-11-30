import ChinaTax.TaxCore

namespace ChinaTax

inductive IncomeCategory
  | salary
  | laborRemuneration
  | manuscript
  | royalty
  | business
  | propertyLease
  | propertyTransfer
  | interestDividend
  | incidental
deriving DecidableEq, Repr

def isComprehensive : IncomeCategory → Bool
  | .salary => true
  | .laborRemuneration => true
  | .manuscript => true
  | .royalty => true
  | _ => false

inductive WithholdingMethod
  | cumulative
  | perItem (rate : Amount)
  | none
deriving Repr

structure IncomeItem where
  category : IncomeCategory
  gross : Amount
  date : DateKey
  domesticSource : Bool

def comprehensiveGross : List IncomeItem → Amount
  | [] => 0
  | item :: rest =>
      (if isComprehensive item.category = true then item.gross else 0) +
        comprehensiveGross rest

def defaultWithholdingMethod : IncomeCategory → WithholdingMethod
  | .salary => .cumulative
  | .laborRemuneration => .perItem ((20 : ℚ) / 100)
  | .manuscript => .perItem ((20 : ℚ) / 100)
  | .royalty => .perItem ((20 : ℚ) / 100)
  | .business => .none
  | .propertyLease => .perItem ((20 : ℚ) / 100)
  | .propertyTransfer => .perItem ((20 : ℚ) / 100)
  | .interestDividend => .perItem ((20 : ℚ) / 100)
  | .incidental => .perItem ((20 : ℚ) / 100)

def perItemWithholding (item : IncomeItem) (method : WithholdingMethod) : Amount :=
  match method with
  | .cumulative => 0
  | .perItem rate => max (item.gross * rate) 0
  | .none => 0

structure DeductionFacts where
  socialInsurance : Amount
  housingFund : Amount
  childrenEducation : Amount
  elderCare : Amount
  infantCare : Amount
  continuingEducation : Amount
  housingInterestOrRent : Amount
  seriousMedical : Amount
  evidenceComplete : Bool
  overlapFree : Bool

def allDeductionAmountsNonneg (facts : DeductionFacts) : Prop :=
  0 ≤ facts.socialInsurance ∧
    0 ≤ facts.housingFund ∧
    0 ≤ facts.childrenEducation ∧
    0 ≤ facts.elderCare ∧
    0 ≤ facts.infantCare ∧
    0 ≤ facts.continuingEducation ∧
    0 ≤ facts.housingInterestOrRent ∧
    0 ≤ facts.seriousMedical

def specialAdditionalDeductionEligible (facts : DeductionFacts) : Prop :=
  allDeductionAmountsNonneg facts ∧ facts.evidenceComplete = true ∧
    facts.overlapFree = true

noncomputable def specialAdditionalDeductions (facts : DeductionFacts) : Amount := by
  classical
  exact if specialAdditionalDeductionEligible facts then
    facts.childrenEducation + facts.elderCare + facts.infantCare +
      facts.continuingEducation + facts.housingInterestOrRent + facts.seriousMedical
  else 0

def socialAndHousingDeduction (facts : DeductionFacts) : Amount :=
  facts.socialInsurance + facts.housingFund

def pitAnnualStandardDeduction : Amount := 60000

noncomputable def annualComprehensiveTaxableBase (items : List IncomeItem)
    (facts : DeductionFacts) (otherDeductions : Amount) : Amount :=
  max (comprehensiveGross items - pitAnnualStandardDeduction -
    socialAndHousingDeduction facts - specialAdditionalDeductions facts -
    otherDeductions) 0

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

noncomputable def annualComprehensiveTaxDue (items : List IncomeItem)
    (facts : DeductionFacts) (otherDeductions : Amount) : Amount :=
  pitTax (annualComprehensiveTaxableBase items facts otherDeductions)

def cumulativeTaxableBase (cumulativeIncome : Amount) (months : Nat)
    (otherDeductions : Amount) : Amount :=
  max (cumulativeIncome - (5000 : Amount) * months - otherDeductions) 0

def monthlyCumulativeWithholding (cumulativeIncome : Amount) (months : Nat)
    (priorPrepaid otherDeductions : Amount) : Amount :=
  max (pitTax (cumulativeTaxableBase cumulativeIncome months otherDeductions) -
    priorPrepaid) 0

structure SettlementResult where
  prepaid : Amount
  liability : Amount
  refund : Amount
  additional : Amount
deriving Repr

def annualSettlement (liability prepaid : Amount) : SettlementResult :=
  if liability ≥ prepaid then
    { prepaid := prepaid, liability := liability, refund := 0,
      additional := liability - prepaid }
  else
    { prepaid := prepaid, liability := liability, refund := prepaid - liability,
      additional := 0 }

theorem annualSettlement_additional_nonneg (liability prepaid : Amount) :
    0 ≤ (annualSettlement liability prepaid).additional := by
  by_cases h : liability ≥ prepaid
  · unfold annualSettlement
    split
    · rename_i h'
      change 0 ≤ liability - prepaid
      linarith
    · contradiction
  · simp [annualSettlement, h]

end ChinaTax
