# Zakat — Combinatorial Disagreement Adjudication

Date: 2026-12-05.

- Script: `7_Mathematical_Verification/adjudicate_combinatorial.py`.
- Data: `combinatorial_adjudication.json`, every row with its configuration and both outputs.

## 1. Scope

The combinatorial (pairwise) suite runs every configuration through two implementations:

- **the independent oracle**;
- **the earlier reference implementation**, the implementation we are checking.

They disagreed on **64** configurations. Each disagreement was assigned to one class by a rule written in the script, not by hand-picking. Each class was then judged against the specification (ALG-STATUS-01, invariant I4) and rulebook v2.

## 2. Result

| Verdict | Configurations |
|---|---|
| ORACLE_CORRECT (the defect is in the reference) | **56** |
| SPEC_AMBIGUITY (both answers are defensible; a decision is needed) | **8** |
| REFERENCE_CORRECT (the defect is in the oracle) | **0** |

| Class | n | Oracle | Reference | Verdict and reason | Cases |
|---|---|---|---|---|---|
| A: crash on a missing FX rate | 5 | INCOMPLETE_ASSESSMENT, no amount | crash, `KeyError: 'EUR'` | ORACLE_CORRECT. A missing rate must give an incomplete result, not a crash | CIT-252..256 |
| B: crash on cash events | 9 | e.g. ESTIMATED 187.50 | crash, `TypeError` (unary minus on a string) | ORACLE_CORRECT. Input-handling defect in the reference | CIT-007, 015, 027, 031, 033, 093, 149, 151, 182 |
| C: a number on a non-definitive status | 13 | REQUIRES_USER_CONFIRMATION, no amount | same status with 0.00 | ORACLE_CORRECT. Invariant I4 and F-APP-12: a non-definitive status carries no amount | CIT-016, 032, 034, 051, 066, 075, 126, 130, 134, 136, 186, 189, 192 |
| D: range built on an unknown input | 4 | REQUIRES_USER_CONFIRMATION | same, plus a range of 0–500 | ORACLE_CORRECT. A range that depends on a guessed debt figure is not a bound | CIT-037, 077, 137, 142 |
| E: user confirmation vs expert review | 11 | REQUIRES_USER_CONFIRMATION | REQUIRES_EXPERT_REVIEW | ORACLE_CORRECT. ALG-STATUS-01 puts the user's facts before expert questions | CIT-008, 041, 052, 053, 073, 080, 143, 157, 158, 163, 200 |
| **F: missing debt, assets below Nisab** | **8** | REQUIRES_USER_CONFIRMATION | BELOW_NISAB, 0.00 | **SPEC_AMBIGUITY: new conflict C-26** | CIT-038, 039, 059, 060, 064, 074, 123, 124 |
| G: missing information vs Hawl not completed | 5 | REQUIRES_USER_CONFIRMATION | HAWL_NOT_COMPLETED, 0.00 | ORACLE_CORRECT. The missing fact must be asked before the anniversary | CIT-019, 132, 147, 184, 196 |
| H: missing input treated as zero | 2 | REQUIRES_USER_CONFIRMATION | ESTIMATED 250.00 | ORACLE_CORRECT. The reference silently fills the input with 0 | CIT-006, 141 |
| I: degenerate range [0,0] | 7 | HAWL_NOT_COMPLETED | REQUIRES_EXPERT_REVIEW [0.00, 0.00] | ORACLE_CORRECT. A one-value range is not an expert question; the Hawl result is definite | CIT-025, 026, 063, 087, 168, 191, 212 |

## 3. Class F: C-26, open

**The case:** a debt's amount is unknown, but the assets **alone** are already below Nisab.

- A debt can only lower net wealth, so no value of the debt can make Zakat due.
- The oracle still asks the user, because the specification orders missing information first, with no exception for this case.
- The reference and the app (`Zakat::Calculator::DEBT_ONLY_MISSING`) report BELOW_NISAB.

**Check:** removing the debts from all 8 configurations makes the oracle report BELOW_NISAB in every one. This confirms that the debt is the only missing input in each.

**Recommendation for the owner (not applied):** amend ALG-STATUS-01 so that missing inputs which can only lower wealth do not block a below-Nisab result. The app already behaves this way. If the amendment is accepted, the oracle needs the same exception.

## 4. Effect on the app

The disagreements above are between the oracle and the reference. The app itself is compared with the oracle separately. `run_app_differential.py` runs 69 app-level scenario × school cases through the real Rails models, with daily stored prices and rates:

| | Matches | Expected differences | Unexpected |
|---|---|---|---|
| Before repair (b0d61ccb6) | 43 | 24 | 2 |
| After repair | **64** | 5 | **0** |

The 5 expected differences:

- **APP-SEP ×3.** The app reports 150 where the oracle gives the range 150–225. The app cannot link a manually entered gift to the spending recorded in a specific account.
- **APP-SILVER.** Conflict C-06.
- **APP-G12-maliki.** Conflict C-10.

All 5 are listed in `ZAKAT_REMAINING_BLOCKERS.md`.
