# Zakat — Oracle Self-Mutation

Date: 2026-12-05.

- Script: `7_Mathematical_Verification/mutation/oracle_mutants.py`.
- Results: `oracle_mutation_results.json` and `oracle_mutation_log.txt`.

**Purpose.** The independent oracle is the reference for the app's expected values. If a seeded defect in the **oracle** goes unnoticed, the oracle's agreement with the app proves less. Each mutant is one deliberate defect in `ZAKAT_INDEPENDENT_ORACLE.py`.

## 1. Kill criteria

| Criterion | What it compares | Size |
|---|---|---|
| HAND | The mutated oracle against hand-worked expected values: the math cases' `expected_*` and the adversarial `hand_expected` | 848 checks (847 pass on the unmutated oracle; the 1 exception is ADV-K03/hanbali, the known two-run bracket ordering, whose exhaustive range is right) |
| DIFF | The mutated oracle against the unmutated oracle on the golden, adversarial and combinatorial inputs, plus 3,000 calendar dates | 926 cases + 3,000 dates |
| UNIT (added after the run) | `test_oracle_units.py`: hand-worked tests of `hawl_machine` | 3 tests |

## 2. Result

| | Mutants |
|---|---|
| Applied | 34 |
| Killed by HAND | 25 |
| Killed by HAND or DIFF (original run, 2,898 s) | **30/34** |
| Survived the original run | O15, O26, O30, O31 |
| Killed afterwards by the new UNIT test | O15 |
| **Final** | **31/34 killed; 3 equivalent (no input can tell them apart)** |

## 3. The four survivors

| Mutant | Change | Verdict | Reason |
|---|---|---|---|
| O15 | Endpoints rule: a failed anniversary does not reset the Hawl | **Real gap, now killed** | No case had wealth below Nisab exactly on an anniversary, then above it again before the next one. `test_endpoints_failed_anniversary_resets`: the correct oracle restarts on day 11 and completes on day 21; the mutant keeps day 0 and completes on day 20. Verified: passes on the oracle, fails on O15 |
| O26 | Net wealth W not clamped at 0 | **Equivalent** | W is used only after `qualifies(W, …)`, which needs W ≥ Nisab > 0. Gold and silver pools have no debt (W = value ≥ 0). A negative W can never reach the amount computation |
| O30 | BELOW_NISAB / HAWL_NOT_COMPLETED carry `total_due` instead of 0 | **Equivalent** | `total_due` grows only for pools that report ESTIMATED or INSUFFICIENT. If any pool does, the precedence makes the final status one of those. So whenever the final status is BELOW or HNC, `total_due` = 0 |
| O31 | The `lot_debt` switch's meaning of 0 and 1 swapped | **Equivalent under the exhaustive bracket** | `lot_debt` is an ACCOUNTING switch bracketed both ways. Swapping the labels keeps the same set of combinations, so the exhaustive range is unchanged. Only the two-run bracket's pairing could change, which is the known ADV-K03 approximation. Asserting that would test a defect |

## 4. Killed mutants (30)

They cover:

- the rate and Nisab grams (O01–O03);
- staleness, the Hijri leap year and the epoch, day-30 clamping (O04–O07);
- as-of selection (O08, O09);
- the continuity rules (O10–O14);
- lot order, maturity and impossible history (O16–O18);
- the comparison operator (O19);
- the parts test (O20);
- karat (O21);
- the debt share (O22);
- non-human creditors (O23);
- the Maliki surplus (O24);
- debt subtraction (O25);
- the gold pool's Nisab (O27);
- censoring (O28);
- status precedence (O29);
- the lots policy (O32);
- bracket escalation (O33);
- lower-of-two (O34).

The full table is in `oracle_mutation_log.txt`.
