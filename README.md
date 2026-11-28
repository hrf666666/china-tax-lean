# China Tax Lean

中国大陆税务计费的 Lean 4 机器检查内核。

## 当前范围

- 个人所得税：年度综合所得、标准扣除、税率表和速算扣除数。
- 企业所得税：标准税率下的应纳税所得额与应纳税额。
- 增值税：价税分离、销项税、进项抵扣、留抵结转和简易计税参数。
- 其他税种暂不建模。

所有金额使用精确有理数 `ℚ`。舍入、申报期限、征管流程、优惠资格和交易资格由调用方或后续模块处理。

## 服务器验证

服务器工作目录为 `/root/china-tax-lean`，使用 Lean 4.36.0 和 Mathlib 4.36.0。

```sh
ELAN_HOME=/root/china-tax-lean/.elan-home /root/china-tax-lean/.elan-home/bin/lake build
ELAN_HOME=/root/china-tax-lean/.elan-home /root/china-tax-lean/.elan-home/bin/lake env lean ChinaTaxTest.lean
```

## 法律边界

本仓库是可审计的算术内核，不构成税务申报软件或法律意见。详见 `LEGAL_SCOPE.md`。
