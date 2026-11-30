# China Tax Lean

中国大陆税制与税务流程的 Lean 4 机器检查项目。

## 覆盖范围

### 个人所得税

- 工资薪金、劳务报酬、稿酬、特许权使用费等收入分类；
- 社会保险、住房公积金、专项附加扣除和其他扣除的证据/重复扣除门；
- 综合所得年度计税、累计预扣、预缴税额抵算、补税和退税。

### 企业所得税

- 应纳税所得额和标准税率；
- 小型微利企业资格参数；
- 研发费用加计扣除证据门；
- 亏损结转和资产计税基础折旧。

### 增值税与发票

- 一般/小规模纳税人资格；
- 进项抵扣与进项转出；
- 出口零税率、免税和按率计税参数；
- 期末留抵退税上限；
- 含税价分离、按分舍入、城市维护建设税和教育附加。

### 其他税种与流程

- 注册表覆盖中国大陆 18 个税种；
- 为消费税、关税、印花税、房产税、土地增值税、契税等提供参数化代表性公式；
- 发票开具/红字/作废、申报/更正/缴款/退税/检查、滞纳金、复议和诉讼状态机。

## 运行

服务器工作目录为 `/root/china-tax-lean`，使用 Lean 4.36.0、Mathlib 4.36.0，CPU 核 0–3：

```sh
export ELAN_HOME=/root/china-tax-lean/.elan-home
export PATH=/root/china-tax-lean/.elan-home/bin:$PATH
taskset -c 0-3 .elan-home/bin/lake build
taskset -c 0-3 .elan-home/bin/lake env lean ChinaTax/TaxCoreTest.lean
taskset -c 0-3 .elan-home/bin/lake env lean ChinaTax/IndividualIncomeTaxTest.lean
taskset -c 0-3 .elan-home/bin/lake env lean ChinaTax/EnterpriseIncomeTaxTest.lean
taskset -c 0-3 .elan-home/bin/lake env lean ChinaTax/ValueAddedTaxTest.lean
taskset -c 0-3 .elan-home/bin/lake env lean ChinaTax/OtherTaxesTest.lean
taskset -c 0-3 .elan-home/bin/lake env lean ChinaTax/TaxAdministrationTest.lean
taskset -c 0-3 .elan-home/bin/lake env lean TaxSystemTest.lean
```

## 边界

税率、优惠资格、地方参数、申报期限和法律解释按 `RuleWindow`、事实输入和来源标识进入模型。项目是可审计的计费与流程内核，不替代税务申报软件、电子发票平台、税务机关系统或专业法律意见。完整边界见 `LEGAL_SCOPE.md`。
