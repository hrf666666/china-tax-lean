# China Tax System Expansion Design

## Goal

Expand the standalone `china-tax-lean` repository from three arithmetic cores to a versioned mainland China tax-system model covering individual income tax, enterprise income tax, VAT, the remaining domestic tax categories, and the shared invoice, filing, collection and dispute workflows.

## Scope

The model covers 18 domestic tax categories as a registry and gives each category an explicit implementation status. The first three categories receive executable arithmetic and eligibility rules; the remaining categories receive typed bases, rates/parameters, source metadata, and executable representative formulas before more specialized exemptions are added.

Current-law rules are separated from policy drafts. Every rule carries an effective interval and source identifier. A rule cannot be used for a date outside its interval.

## Architecture

- `TaxCore.lean`: exact amounts, fen rounding, effective dates, jurisdictions, taxpayer identities, source metadata, rule status and common validation errors.
- `IndividualIncomeTax.lean`: income categories, deductions, special additional deduction eligibility, withholding and annual reconciliation.
- `EnterpriseIncomeTax.lean`: standard tax, small low-profit qualification, R&D super-deduction, losses and asset tax bases.
- `ValueAddedTax.lean`: taxpayer qualification, input transfer, exports, excess-credit refunds, invoice rounding and surcharges.
- `OtherTaxes.lean`: registry and parameterized formulas for the remaining domestic taxes.
- `TaxAdministration.lean`: invoice, filing, payment, inspection, penalty, reconsideration and litigation states.
- `ChinaTaxTest.lean`: compile-time examples and theorem checks for each public interface.
- `LEGAL_SCOPE.md` and `VALIDATION_RECEIPT.md`: official-source map, effective dates, assumptions and server evidence.

## Non-goals

This is a machine-checked calculation and workflow model. It does not replace tax registration, tax bureau systems, official e-invoice platforms, legal advice, or case-specific professional review.
