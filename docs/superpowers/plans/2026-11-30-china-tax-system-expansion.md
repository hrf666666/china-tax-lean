# China Tax System Expansion Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task with verification checkpoints.

**Goal:** Build a versioned Lean 4 model for mainland China taxes, tax calculation, invoices, filing and collection workflows, with executable tests on bi150 and a corrected GitHub `main` tree.

**Architecture:** Keep exact arithmetic and legal metadata in a shared core. Implement the three existing tax families as focused modules, then add a complete 18-tax registry and separate administrative state machines. No module may silently apply a rule without an effective date, jurisdiction and source.

**Tech Stack:** Lean 4.36.0, Mathlib 4.36.0, Lake, server CPU cores 0–3, Python 3.11 Paramiko only for remote transport.

**Spec:** `docs/superpowers/specs/2026-11-30-china-tax-system-design.md`

## Global Constraints

- All code, builds and Git operations run in `/root/china-tax-lean` on bi150; do not develop or compile the tax project locally.
- Use exact `ℚ` for computation and explicit `Nat` fen rounding for invoice settlement.
- Every rule exposes `effectiveFrom`, `effectiveTo`, `jurisdiction`, `sourceId` and `status`.
- Current law, effective regulations and public consultation drafts are separate statuses; drafts are never callable by current-law calculators.
- Run Lake and Lean with CPU affinity `0-3`; no GPU.
- Do not claim complete legal coverage where the rule is parameterized or marked conditional.

---

### Task 1: Shared tax core and rule metadata

**Files:**
- Create: `TaxCore.lean`
- Create: `TaxCoreTest.lean`
- Modify: `lakefile.toml` to expose `TaxCore`
- Modify: `README.md` and `LEGAL_SCOPE.md`

**Interfaces:**
- `structure RuleWindow` with `effectiveFrom : Nat`, `effectiveTo : Option Nat`, `jurisdiction : String`, `sourceId : String`, `status : RuleStatus`.
- `def activeOn (w : RuleWindow) (date : Nat) : Prop`.
- `def roundFen (amount : ℚ) : Nat` using half-up rounding on non-negative amounts.
- `inductive TaxpayerKind | Individual | Enterprise | SmallScale | General`.
- `inductive TaxKind` with all 18 domestic tax categories.
- `structure TaxRule (α) where window : RuleWindow; calculate : α → ℚ`.

- [ ] Write failing examples for date activation, draft rejection, negative-amount rejection and fen rounding.
- [ ] Run `lake env lean TaxCoreTest.lean`; confirm missing declarations fail.
- [ ] Implement the structures and proofs that active rules are date-gated and rounding is deterministic.
- [ ] Run the test file and `lake build`; require exit code 0.
- [ ] Commit `feat: add versioned tax core` on the server.

### Task 2: Individual income tax

**Files:**
- Create: `IndividualIncomeTax.lean`
- Create: `IndividualIncomeTaxTest.lean`

**Interfaces:**
- `inductive IncomeCategory | Salary | LaborRemuneration | Manuscript | Royalty | Business | PropertyLease | PropertyTransfer | InterestDividend | Incidental`.
- `structure IncomeItem` with category, gross amount, date, payer and domestic-source flag.
- `structure DeductionFacts` with social insurance, housing fund, children education, elder care, infant care, continuing education, housing interest/rent, medical and other lawful deductions.
- `def eligibleSpecialAdditionalDeduction : DeductionFacts → Prop`.
- `def annualComprehensiveBase`, `def monthlyCumulativeWithholding`, `def annualSettlement`.
- `structure SettlementResult` with prepaid, final liability, refund and additional payment.

- [ ] Add failing examples for category separation, eligible/ineligible special deductions, cumulative withholding and annual prepaid-tax credit.
- [ ] Implement the category and deduction predicates as explicit inputs; no deduction is granted by name alone.
- [ ] Implement cumulative monthly withholding and annual reconciliation over a supplied income list.
- [ ] Prove that a nonnegative prepaid amount cannot increase final liability.
- [ ] Build and run tests on server; commit `feat: formalize individual income tax flows`.

### Task 3: Enterprise income tax

**Files:**
- Create: `EnterpriseIncomeTax.lean`
- Create: `EnterpriseIncomeTaxTest.lean`

**Interfaces:**
- `structure EnterpriseFacts` with resident status, revenue, deductible costs, employee count, asset value and R&D facts.
- `def smallLowProfitEligible` with explicit threshold parameters and effective window.
- `def researchSuperDeduction` with expense category, eligible percentage and evidence flag.
- `def lossCarryForward` over a finite year sequence.
- `structure AssetTaxBasis` with acquisition cost, tax basis, useful life, residual value and method.
- `def enterpriseTaxableIncome`, `def enterpriseTaxDue`.

- [ ] Add failing examples for eligibility gates, R&D evidence failure, loss use order and asset-basis depreciation.
- [ ] Implement the standard 25% path and parameterized preferential paths separately.
- [ ] Prove loss carry-forward never creates a negative taxable base and asset deductions do not exceed basis under the stated assumptions.
- [ ] Build and run tests; commit `feat: formalize enterprise income tax adjustments`.

### Task 4: Value-added tax and invoice arithmetic

**Files:**
- Create: `ValueAddedTax.lean`
- Create: `ValueAddedTaxTest.lean`
- Create: `Invoice.lean`

**Interfaces:**
- `structure VatRegistration` with taxpayer kind, registration date, industry and method.
- `def inputCreditAllowed`, `def inputCreditTransfer`, `def exportVatTreatment`.
- `def excessCreditRefund` with eligibility flags and period amount.
- `def invoiceTaxExclusive`, `def invoiceTax`, `def invoiceGross` using fen rounding.
- `def urbanMaintenanceSurcharge`, `def educationSurcharge`.

- [ ] Add failing examples for general/small-scale qualification, blocked input transfer, export zero-rating parameter, refund ceiling, and tax-inclusive invoice rounding.
- [ ] Implement VAT settlement without mixing invoice rounding with exact tax liability.
- [ ] Prove rounded invoice parts sum to the rounded gross amount under the declared policy.
- [ ] Build and run tests; commit `feat: formalize VAT registration invoice and refund rules`.

### Task 5: Remaining domestic tax registry

**Files:**
- Create: `OtherTaxes.lean`
- Create: `OtherTaxesTest.lean`

**Interfaces:**
- `inductive TaxKind` constructors for VAT, PIT, CIT, Consumption, Customs, Stamp, Property, UrbanLandUse, LandValueAdded, Deed, Resource, VehicleVessel, VehiclePurchase, Environmental, CultivatedLand, Tobacco, UrbanMaintenance, EducationSurcharge and VesselTonnage; the registry records tax scope and whether a category is a tax or surcharge.
- `structure TaxBase` with amount, unit, location, date and evidence.
- `def consumptionTax`, `def customsDuty`, `def stampTax`, `def propertyTax`, `def landValueAddedTax` and parameterized representatives for the remaining categories.
- `def taxRegistry : List TaxDescriptor` and theorem that every supported `TaxKind` has exactly one descriptor.

- [ ] Add one failing registry completeness example per category.
- [ ] Implement explicit parameterized formulas with source windows; do not invent universal rates where the law depends on goods, location or contract type.
- [ ] Prove registry uniqueness and nonnegative settlement for each representative formula.
- [ ] Build and run tests; commit `feat: add domestic tax registry and representative formulas`.

### Task 6: Invoice, filing and administration workflows

**Files:**
- Create: `TaxAdministration.lean`
- Create: `TaxAdministrationTest.lean`

**Interfaces:**
- `inductive InvoiceState | Draft | Issued | RedLetter | Voided`.
- `inductive FilingState | NotDue | Due | Submitted | Corrected | Paid | Refunded | Audited`.
- `inductive DisputeState | None | Reconsideration | Litigation | Closed`.
- `structure FilingDeadline` with period, due date, extension rule and source.
- `def advanceState`, `def latePenalty`, `def disputeDeadline`.

- [ ] Add failing transition examples for invalid invoice state changes, late filings, corrections, refunds and dispute deadlines.
- [ ] Implement state transitions with explicit prerequisites and immutable event history.
- [ ] Prove that a closed filing cannot be edited without a correction event.
- [ ] Build and run tests; commit `feat: formalize filing collection and dispute states`.

### Task 7: Integration, documentation and GitHub release

**Files:**
- Modify: `README.md`, `LEGAL_SCOPE.md`, `VALIDATION_RECEIPT.md`
- Create: `TaxSystemTest.lean`

- [ ] Write integration tests combining PIT, CIT, VAT, an additional tax, invoice rounding and a filing workflow.
- [ ] Run `git diff --check` and scan tracked files for credentials and old `GlobalLightfieldTheory` paths.
- [ ] Run the full server build and every test file under `taskset -c 0-3`.
- [ ] Record exact Lean/Lake versions, command exit codes, file SHA-256 values and Git commit.
- [ ] Replace the GitHub `main` tree with the verified server tree and compare every path and blob SHA.
- [ ] Confirm the server worktree is clean and temporary upload scripts are absent.

## Self-review

- Every requested subsystem maps to at least one task: income classification and deductions (Task 2), enterprise preferences/assets/losses (Task 3), VAT qualification/refunds/invoices/surcharges (Task 4), 18-tax registry (Task 5), filing/invoice/collection/penalty/dispute (Task 6).
- Legal uncertainty is represented by rule parameters and statuses rather than hidden assumptions.
- No task depends on an undefined module or test file; each public interface is named before use.
