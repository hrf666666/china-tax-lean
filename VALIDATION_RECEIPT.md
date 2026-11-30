# Server validation receipt

- Work directory: `/root/china-tax-lean`
- Host: bi150 (`10.70.251.39:31871`), CPU-only, cores 0–3
- Date: 2026-11-30 (Asia/Shanghai)
- Toolchain: Lean 4.36.0, Lake 5.0.0, Mathlib 4.36.0

## Modules

- `ChinaTax/TaxCore.lean`
- `ChinaTax/IndividualIncomeTax.lean`
- `ChinaTax/EnterpriseIncomeTax.lean`
- `ChinaTax/ValueAddedTax.lean`
- `ChinaTax/Invoice.lean`
- `ChinaTax/OtherTaxes.lean`
- `ChinaTax/TaxAdministration.lean`
- `TaxSystemTest.lean`

## Server verification

- `taskset -c 0-3 .elan-home/bin/lake build` -> `BUILD_EXIT:0`
- `ChinaTax/TaxCoreTest.lean` -> `0`
- `ChinaTax/IndividualIncomeTaxTest.lean` -> `0`
- `ChinaTax/EnterpriseIncomeTaxTest.lean` -> `0`
- `ChinaTax/ValueAddedTaxTest.lean` -> `0`
- `ChinaTax/OtherTaxesTest.lean` -> `0`
- `ChinaTax/TaxAdministrationTest.lean` -> `0`
- `TaxSystemTest.lean` -> `0`

Warnings are limited to Mathlib module-system import suggestions and two unused parameter names in parameterized formulas; no Lean errors remain.
