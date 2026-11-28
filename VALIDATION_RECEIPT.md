# Server validation receipt

- Work directory: `/root/china-tax-lean`
- Host: bi150 (`10.70.251.39:31871`), CPU-only, cores 0–3
- Date: 2026-11-28 (Asia/Shanghai)
- Toolchain: Lean 4.36.0, Lake 5.0.0, Mathlib 4.36.0

## Commands

```sh
ELAN_HOME=/root/china-tax-lean/.elan-home taskset -c 0-3 /root/china-tax-lean/.elan-home/bin/lake build
ELAN_HOME=/root/china-tax-lean/.elan-home taskset -c 0-3 /root/china-tax-lean/.elan-home/bin/lake env lean ChinaTaxTest.lean
```

## Results

- `BUILD_EXIT:0`
- `TEST_EXIT:0`
- The repository tree contains the standalone tax project only.
- No `GlobalLightfieldTheory` source or test file is part of the corrected tree.
