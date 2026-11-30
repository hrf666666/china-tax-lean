import ChinaTax.ValueAddedTax
import ChinaTax.Invoice
import Mathlib.Tactic.NormNum

open ChinaTax

def generalRegistration : VatRegistration :=
  { kind := .generalVat, registrationDate := 20260101, industry := "services" }

def smallRegistration : VatRegistration :=
  { kind := .smallScaleVat, registrationDate := 20260101, industry := "services" }

example : inputCreditAllowed generalRegistration true := by
  simp [inputCreditAllowed, generalRegistration]

example : ¬ inputCreditAllowed smallRegistration true := by
  simp [inputCreditAllowed, smallRegistration]

example : inputCreditTransfer 100 true = 100 := by
  norm_num [inputCreditTransfer]

example : inputCreditTransfer 100 false = 0 := by
  norm_num [inputCreditTransfer]

example : exportVatDue .zeroRated 1000 ((13 : ℚ) / 100) = 0 := by
  norm_num [exportVatDue]

example : exportVatDue (.taxedAt ((13 : ℚ) / 100)) 1000 ((13 : ℚ) / 100) = 130 := by
  norm_num [exportVatDue, vatOutput]

example : excessCreditRefund 130 300 100 true = 100 := by
  norm_num [excessCreditRefund]

example : excessCreditRefund 130 300 100 false = 0 := by
  norm_num [excessCreditRefund]

example : invoiceTaxExclusive 113 ((13 : ℚ) / 100) = 100 := by
  norm_num [invoiceTaxExclusive]

example : invoiceTax 100 ((13 : ℚ) / 100) = 13 := by
  norm_num [invoiceTax, vatOutput]

example : invoiceGross 100 ((13 : ℚ) / 100) = 113 := by
  norm_num [invoiceGross, invoiceTax, vatOutput]

example : invoiceRoundedNet 100 ((13 : ℚ) / 100) = 10000 := by
  norm_num [invoiceRoundedNet, roundFen]

example : invoiceRoundedTax 100 ((13 : ℚ) / 100) = 1300 := by
  norm_num [invoiceRoundedTax, invoiceTax, vatOutput, roundFen]

example : invoiceRoundedGross 100 ((13 : ℚ) / 100) = 11300 := by
  norm_num [invoiceRoundedGross, invoiceGross, invoiceTax, vatOutput, roundFen]

example : urbanMaintenanceSurcharge 130 ((7 : ℚ) / 100) = 91 / 10 := by
  norm_num [urbanMaintenanceSurcharge]

