# Zakat — Repair Progress

Branch: `fix/zakat-verification-repairs`, created from `feature/smart-zakat` at b0d61ccb6.

Commits:

- 78e516e79: result contract, Hawl scan and historical prices.
- 6526e0edb: result view, rate import and backfill, test clock.
- 7fb5eed63 and c77f0c4bb: tests that kill the R-F08 and R-H03 mutants.
- 843da40be: F-APP-13 (account currencies valued from stored rates).
- The next commit: UI-01 label, backfill row count, verification reports.

Local only; not pushed.

Statuses used: NOT_STARTED, REPRODUCED, ALREADY_FIXED, FIXED, VERIFIED, BLOCKED, REQUIRES_EXPERT_REVIEW, NOT_REPRODUCIBLE.

**VERIFIED** means all of the following:

- the regression test fails on b0d61ccb6 (or its mutant re-introducing the defect is killed);
- the test passes now;
- the app–oracle differential case matches.

Common paths:

- `test/models/zakat/verification_regressions_test.rb` is "VRT".
- Mutants are in `7_Mathematical_Verification/mutation/app_mutants_repaired.py`; scores are in `docs/zakat/verification/ZAKAT_REGRESSION_TEST_RESULTS.md`.

## Application findings

| ID | Reproduction (b0d61ccb6) | Status | Root cause | Files | Expected | Actual before | Fix | Test | Result | Blockers |
|---|---|---|---|---|---|---|---|---|---|---|
| F-APP-01 | APP-MID × 5 schools: status `due` 250.00 on 2025-08-01, while `completes_on` is 2025-12-21 | VERIFIED | Status taken from net wealth ≥ Nisab without checking the anniversary | calculator.rb, hawl_tracker.rb | `hawl_not_completed`; `zakat_due` nil; `projected_zakat_due` 250.00 | `due` 250.00 | Status requires a completed Hawl; the projection moved to its own field | VRT "F-APP-01"; mutant R-F01 | pass | — |
| F-APP-02 | APP-OPEN-hanafi: Hawl started below Nisab is accepted | VERIFIED | No Nisab check on the opening day for start_and_end | hawl_tracker.rb | Hawl starts only on a day at or above Nisab | started below | Opening-day check in the scan | VRT "F-APP-02"; R-F02 | pass | — |
| F-APP-03 | APP-OVD × 2: overdraft −1,000 counted as +1,000 wealth | VERIFIED | `abs` on the balance | asset_collector.rb | Overdraft is a debt, handled by the debt_deduction rule | counted as wealth | Signed balances; `overdraft_item` | VRT "F-APP-03"; R-F03 | pass | — |
| F-APP-04 | APP-JDEBT-palestine: joint debt's amount due now not scaled | VERIFIED | Share applied to the balance but not to `currently_due` | asset_collector.rb | due × share | full due | Share applied | VRT "F-APP-04"; R-F04 | pass | — |
| F-APP-05 | APP-ROUND × 2: Nisab from a 4-dp per-gram price | VERIFIED | `round(4)` before the comparison | metal_prices.rb | unrounded comparison | off by up to 0.00425 × 85 | Rounds for display only | VRT "F-APP-05", M22; mutant M22 | pass | — |
| F-APP-06 | APP-PAST × 2: after the anniversary, assessed at today's value | VERIFIED | Assessment date = request date | calculator.rb | Assessed on the anniversary; `assessed_on` ≠ `requested_on` | today's value | `assessment_on_anniversary` | VRT "F-APP-06"; R-F06 | pass | — |
| F-APP-07 | APP-CENS × 2: unknown history before the start gives `due`, `estimated: false` | VERIFIED | Censoring ignored; the scan restarted at the first known day | hawl_tracker.rb, calculator.rb | `insufficient_history`, estimate only, blocker `history_before_start_unknown` | `due` | Censored presumed-start branch; status `insufficient_history` | VRT "F-APP-07"; R-F07 | pass | — |
| F-APP-08 | APP-SEP × 3: separate-Hawl manual cash left out of the Nisab test | VERIFIED (Nisab inclusion) | Separate-Hawl items were dropped from the Nisab total | calculator.rb | Counts toward Nisab; its Zakat follows its own Hawl | excluded | Counted toward Nisab at full value | VRT "F-APP-08"; R-F08 | pass | Remaining expected difference: app 150 vs oracle range 150–225. A manual gift cannot be linked to an account's spending (`ZAKAT_REMAINING_BLOCKERS.md`, APP-SEP) |
| F-APP-09 | APP-LIFO × 3: lowest balance (LIFO, upper end) shown as the matured amount | VERIFIED | The floor was the only figure | asset_collector.rb, calculator.rb | FIFO–LIFO range, `requires_review` when the bounds differ | single figure | lower_bound / upper_bound | VRT "F-APP-09"; R-F09 | pass | Which order applies is a scholar question (spending order) |
| F-APP-10 | APP-2Y-palestine: the scan stops at the first anniversary | VERIFIED | `break` after the first completion | hawl_tracker.rb | Every anniversary is listed; the latest one is used | first only | Scan continues | VRT "F-APP-10"; R-F10 | pass | — |
| F-APP-11 | status/amount contradictions (e.g. `below_nisab` with an amount) | VERIFIED | No single result contract | calculator.rb, breakdown_line.rb, yearly_record.rb, get_zakat_summary.rb, views | One contract: `zakat_due` only when definitive | mixed | `definitive?`, `projected_zakat_due`, `estimated_zakat_due`, bounds, `blockers` | VRT "F-APP-11/F-APP-12" (`assert_contract`) | pass | — |
| F-APP-12 | missing-information status carries a number | VERIFIED | Same | same | `missing_information`, `zakat_due` nil | 0.00 | Same | same test | pass | — |

## History and look-ahead findings

| ID | Reproduction | Status | Root cause | Files | Fix | Test | Result |
|---|---|---|---|---|---|---|---|
| H-01 | A manual price entered today is applied to 2024 days | VERIFIED | No date bound on the manual price | metal_prices.rb | Valid from the day entered, for 31 days | VRT "H-01"; R-H01 | pass |
| H-02 | Carried-forward daily rates never expire; a later observation was used | VERIFIED | No staleness or as-of rule | rate_history.rb (new), metal_prices.rb | As-of lookup, maximum age 7 days (`ZAKAT_RATE_MAX_AGE_DAYS`) | VRT "H-02" × 3; R-H02a/b | pass |
| H-03 | Days before the first stored rate use today's price | VERIFIED | Fallback to the live price for any date | hawl_tracker.rb | Live price used for today only; past days without a stored rate are unknown | R-H03 and the hawl_tracker tests | pass |
| H-04 | Suggested Hawl start compares past days with today's Nisab | VERIFIED | One Nisab for every day | hawl_tracker.rb | Each day uses its own Nisab | `hawl_tracker_test.rb` "H-04" | pass |

## Mutation-killing tests requested by the spec

All six are in VRT and pass. They are killed in the repaired mutation run; see `ZAKAT_REGRESSION_TEST_RESULTS.md`.

| ID | Test |
|---|---|
| M01 | Exactly at Nisab is due in every school; one cent below is not |
| M11 | `>=` on the opening day and in the scan |
| M14 | The anniversary of a restarted Hawl is Hijri (354/355 days), not 365 |
| M22 | The Nisab is compared unrounded |
| M23 | Rounding is half-up (212.505 → 212.51) |
| M33 | Manual wealth counts in the scan only from its acquisition date |

## Other work items

| Item | Status | Where |
|---|---|---|
| One authoritative result contract | VERIFIED | calculator.rb; VRT `assert_contract`; API and assistant output; `_result_detail` view |
| Real market data | DONE (COMEX proxy for metals; BoI/ECB for FX) | `verification/ZAKAT_REAL_DATA_EVIDENCE.md` |
| Rate import, backfill and daily job | DONE; provider backfill BLOCKED (no key) | `verification/ZAKAT_DATA_IMPORT_INSTRUCTIONS.md` |
| Dar al-Ifta 7,000 JOD | Checked against real prices; primary source not fetched | `ZAKAT_REAL_DATA_EVIDENCE.md` §3 |
| Bank API sandbox | BLOCKED (BANK-01) | `verification/ZAKAT_BANK_API_CAPABILITY_REPORT.md` |
| F-APP-13: assessment converted account currencies with `Money#exchange_to` only, so stored rates were unused (found by the hybrid run) | VERIFIED | asset_collector.rb `convert` reads `Zakat::RateHistory` first; VRT "F-APP-13" fails before the fix, passes after; mutant R-F13 |
| UI-01: Hawl page and dashboard said "Due now / The Hawl is complete" for an estimated continuity (found by the browser check) | VERIFIED | `HawlTracker#display_status`; VRT "F-APP-07 (UI)"; checked in the browser |
| R-F08 and R-H03 survived the corrected app mutation run (tests too weak; the H-03 test was shadowed by a Mocha stub) | FIXED | Two new VRT tests; both mutants killed |
| H-05: the shared importer carries rates forward with no age limit (found by the real backfill run) | BLOCKED (needs a schema decision) | `verification/ZAKAT_HISTORICAL_PRICE_VALIDATION.md` §4 |
| Backfill printed "synced 2 rates" for 136 stored rows | FIXED | rate_backfill.rb counts stored rows |
| Test clock time-bomb (found during this work) | FIXED | calculator_test and asset_collector_test froze at 2026-12-04; they failed on clean code after 2026-12-05 00:00 UTC |
| C-06, C-07, C-10, C-26, crypto, Maliki surplus, pooled salary, scholar identity | REQUIRES_EXPERT_REVIEW (left unresolved, as instructed) | `verification/ZAKAT_REMAINING_BLOCKERS.md` |
