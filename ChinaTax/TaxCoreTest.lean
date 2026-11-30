import ChinaTax.TaxCore
import Mathlib.Tactic.NormNum

open ChinaTax

example :
    activeOn
      { effectiveFrom := 20260101, effectiveTo := none, jurisdiction := "CN",
        sourceId := "law", status := .enacted }
      20261130 := by
  simp [activeOn]

example :
    ¬ activeOn
      { effectiveFrom := 20260101, effectiveTo := some 20270101, jurisdiction := "CN",
        sourceId := "law", status := .enacted }
      20270101 := by
  simp [activeOn]

example :
    ¬ ruleUsable
      { effectiveFrom := 20260101, effectiveTo := none, jurisdiction := "CN",
        sourceId := "draft", status := .draft }
      20261130 := by
  simp [ruleUsable, activeOn]

example : TaxKind.valueAdded ≠ TaxKind.customs := by decide
example : roundFen ((123456 : ℚ) / 10000) = 1235 := by norm_num [roundFen]
example : roundFen ((123444 : ℚ) / 10000) = 1234 := by norm_num [roundFen]
