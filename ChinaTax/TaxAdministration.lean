import ChinaTax.TaxCore

namespace ChinaTax

inductive InvoiceState
  | draft
  | issued
  | redLetter
  | voided
deriving DecidableEq, Repr

inductive InvoiceEvent
  | issue
  | redLetter
  | void
deriving DecidableEq, Repr

def advanceInvoice : InvoiceState → InvoiceEvent → Option InvoiceState
  | .draft, .issue => some .issued
  | .issued, .redLetter => some .redLetter
  | .issued, .void => some .voided
  | _, _ => none

inductive FilingState
  | notDue
  | due
  | submitted
  | corrected
  | paid
  | refunded
  | audited
deriving DecidableEq, Repr

inductive FilingEvent
  | becomeDue
  | submit
  | correct
  | pay
  | refund
  | audit
deriving DecidableEq, Repr

def advanceFiling : FilingState → FilingEvent → Option FilingState
  | .notDue, .becomeDue => some .due
  | .due, .submit => some .submitted
  | .submitted, .correct => some .corrected
  | .submitted, .pay => some .paid
  | .corrected, .pay => some .paid
  | .paid, .refund => some .refunded
  | .paid, .audit => some .audited
  | .refunded, .audit => some .audited
  | _, _ => none

structure FilingDeadline where
  period : DateKey
  dueDate : DateKey
  extensionDays : Nat
  sourceId : String

def latePenalty (tax : Amount) (days : Nat) (dailyRate : Amount) : Amount :=
  max tax 0 * days * dailyRate

def disputeDeadline (decisionDate : DateKey) (days : Nat) : DateKey :=
  decisionDate + days

inductive DisputeState
  | none
  | reconsideration
  | litigation
  | closed
deriving DecidableEq, Repr

def advanceDispute : DisputeState → DisputeState → Prop
  | .none, .reconsideration => True
  | .reconsideration, .litigation => True
  | .reconsideration, .closed => True
  | .litigation, .closed => True
  | old, new => old = new

end ChinaTax
