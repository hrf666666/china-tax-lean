import ChinaTax.TaxCore

namespace ChinaTax

structure VatRegistration where
  kind : TaxpayerKind
  registrationDate : DateKey
  industry : String

def inputCreditAllowed (registration : VatRegistration) (evidenceComplete : Bool) : Prop :=
  registration.kind = .generalVat ∧ evidenceComplete = true

def inputCreditTransfer (inputCredit : Amount) (eligible : Bool) : Amount :=
  if eligible = true then inputCredit else 0

inductive ExportTreatment
  | zeroRated
  | exempt
  | taxedAt (rate : Amount)
deriving Repr

def vatOutput (netSales rate : Amount) : Amount := netSales * rate

def exportVatDue (treatment : ExportTreatment) (netSales rate : Amount) : Amount :=
  match treatment with
  | .zeroRated => 0
  | .exempt => 0
  | .taxedAt effectiveRate => netSales * effectiveRate

def excessCreditRefund (outputTax inputCredit cap : Amount) (eligible : Bool) : Amount :=
  if eligible = true then min (max (inputCredit - outputTax) 0) cap else 0

def urbanMaintenanceSurcharge (vatBase rate : Amount) : Amount := vatBase * rate

def educationSurcharge (vatBase rate : Amount) : Amount := vatBase * rate

end ChinaTax
