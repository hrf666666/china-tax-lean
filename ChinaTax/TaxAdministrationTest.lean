import ChinaTax.TaxAdministration
import Mathlib.Tactic.NormNum

open ChinaTax

example : advanceInvoice .draft .issue = some .issued := by
  rfl

example : advanceInvoice .draft .redLetter = none := by
  rfl

example : advanceInvoice .issued .redLetter = some .redLetter := by
  rfl

example : advanceFiling .due .submit = some .submitted := by
  rfl

example : advanceFiling .submitted .pay = some .paid := by
  rfl

example : advanceFiling .paid .correct = none := by
  rfl

example : latePenalty 10000 3 ((1 : ℚ) / 1000) = 30 := by
  norm_num [latePenalty]

example : disputeDeadline 20261130 15 = 20261145 := by
  norm_num [disputeDeadline]

