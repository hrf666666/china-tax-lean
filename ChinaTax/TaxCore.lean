import Mathlib

/-!
# Shared tax-system primitives

All dates in this core use the sortable `YYYYMMDD` integer form. Rule status
and effective windows are explicit so a draft or expired rule cannot silently
enter a current-law calculation.
-/
namespace ChinaTax

abbrev Amount := ℚ
abbrev DateKey := Nat

inductive RuleStatus
  | enacted
  | administrative
  | draft
  | retired
deriving DecidableEq, Repr

structure RuleWindow where
  effectiveFrom : DateKey
  effectiveTo : Option DateKey
  jurisdiction : String
  sourceId : String
  status : RuleStatus

def activeOn (window : RuleWindow) (date : DateKey) : Prop :=
  window.effectiveFrom ≤ date ∧
    match window.effectiveTo with
    | none => True
    | some stop => date < stop

def ruleUsable (window : RuleWindow) (date : DateKey) : Prop :=
  activeOn window date ∧ window.status = .enacted

theorem activeOn_unbounded (window : RuleWindow) (date : DateKey)
    (h : window.effectiveFrom ≤ date) (hTo : window.effectiveTo = none) :
    activeOn window date := by
  simp [activeOn, h, hTo]

theorem expired_not_active (window : RuleWindow) (date stop : DateKey)
    (hFrom : window.effectiveFrom ≤ date)
    (hTo : window.effectiveTo = some stop)
    (hStop : stop ≤ date) :
    ¬ activeOn window date := by
  simp [activeOn, hFrom, hTo, hStop]

theorem draft_not_usable (window : RuleWindow) (date : DateKey)
    (h : window.status = .draft) :
    ¬ ruleUsable window date := by
  simp [ruleUsable, h]

/-- Half-up rounding to a whole fen, represented as an integer. -/
def roundFen (amount : Amount) : Int :=
  Int.floor (amount * 100 + (1 / 2 : ℚ))

theorem roundFen_123456 :
    roundFen ((123456 : ℚ) / 10000) = 1235 := by
  norm_num [roundFen]

theorem roundFen_123444 :
    roundFen ((123444 : ℚ) / 10000) = 1234 := by
  norm_num [roundFen]

inductive TaxpayerKind
  | individual
  | enterprise
  | generalVat
  | smallScaleVat
deriving DecidableEq, Repr

/-- The eighteen mainland China tax categories represented by this project. -/
inductive TaxKind
  | valueAdded
  | consumption
  | enterpriseIncome
  | individualIncome
  | resource
  | urbanMaintenance
  | property
  | stamp
  | urbanLandUse
  | landValueAdded
  | vehicleVessel
  | vehiclePurchase
  | deed
  | farmlandOccupation
  | tobacco
  | environmental
  | customs
  | tonnage
deriving DecidableEq, Repr

inductive FeeKind
  | educationSurcharge
  | localEducationSurcharge
deriving DecidableEq, Repr

structure TaxRule (α : Type) where
  window : RuleWindow
  calculate : α → Amount

structure TaxBase where
  amount : Amount
  jurisdiction : String
  date : DateKey
  evidenceId : String

theorem taxBase_nonneg (base : TaxBase) (h : 0 ≤ base.amount) :
    0 ≤ base.amount := h

end ChinaTax
