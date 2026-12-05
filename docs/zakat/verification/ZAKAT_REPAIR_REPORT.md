# Zakat — Repair Report

- Date: 2026-12-05.
- Branch: `fix/zakat-verification-repairs`, from `feature/smart-zakat` at b0d61ccb6.
- Commits are local only, not pushed.
- The per-finding status table is in `docs/zakat/ZAKAT_REPAIR_PROGRESS.md`.

## 1. What was wrong, in one paragraph

The calculation produced numbers its own facts did not support:

- it reported "due" before the anniversary, after a censored history, and next to missing information;
- it valued past anniversaries at today's prices;
- it used today's or a later price for past days, and a manual price for any date;
- it counted overdrafts as wealth;
- it never checked the opening day;
- it stopped the scan at the first anniversary.

Each defect was reproduced by the app–oracle differential before repair (43 matches, 24 expected differences, 2 unexpected on b0d61ccb6).

## 2. What changed

### One result contract

Applies to `Zakat::Calculator::Result`, the API, the assistant (`get_zakat_summary`), the yearly record and the views.

| Field | Meaning |
|---|---|
| `status` | one of `due`, `below_nisab`, `hawl_not_completed`, `insufficient_history`, `requires_review`, `missing_information` |
| `zakat_due` | set **only** when the result is definitive (`due` / `below_nisab`) |
| `projected_zakat_due` | before the anniversary |
| `estimated_zakat_due` | for censored history |
| `lower_bound` / `upper_bound` | when the spending order matters |
| `blockers` | why the result is not definitive |
| `requested_on` / `assessed_on` | a past anniversary is assessed on its own date |

A yearly record cannot be saved from a non-definitive result (`:result_not_definitive`).

### Hawl scan (`Zakat::HawlTracker`)

- Checks Nisab on the opening day.
- Continues past each anniversary.
- Treats a day without a balance, price or rate as unknown, never as zero.
- When the history before the start is unknown, presumes the start but marks the Hawl censored (an estimate).

### Historical prices (`Zakat::RateHistory`, new)

- Reads the stored rate as of the day; never uses a later observation.
- Has a 7-day staleness limit.
- Resolves pairs directly, then by inverse, then through USD.
- The manual price is valid for 31 days from the day it was entered.
- Today's live price is used for today only.

### Assets (`Zakat::AssetCollector`)

- Signed balances: an overdraft is a debt.
- Joint-debt amounts are scaled by the member's share.
- FIFO/LIFO bounds for the matured part.
- **F-APP-13 (found this round):** account currencies are valued from stored rates, the same way as the scan.

### Rates pipeline

- `Zakat::RateImport` (CSV, validated, rejected rows reported).
- `Zakat::RateBackfill` (provider).
- `ZakatRatesJob` (daily) and the `zakat:rates:*` rake tasks.

### UI

- `_result_detail` shows the estimate, the range, the assessment date and the blockers.
- **UI-01 (found this round):** an ended Hawl with an estimated continuity reads "Period ended; not verified" instead of "Due now".

### Tests

- `verification_regressions_test.rb`: 25 tests, covering F-APP-01..13, H-01..H-03, the 6 spec mutants, the R-F08/R-H03 killers and UI-01.
- `rate_import_test.rb`: 4 tests.
- Updated existing tests to the new contract, with the clock frozen for date-pinned scenarios.

## 3. Defects found during this round (beyond the brief)

| ID | Found by | Status |
|---|---|---|
| TEST-CLOCK | The app mutation run: a no-op control mutant "killed" 21 tests | **Fixed.** `calculator_test` and `asset_collector_test` hard-coded 2026-12-04 as "today" and failed on clean code after 2026-12-05 00:00 UTC. The first mutation score (49/49) was **invalid** and was discarded |
| R-F08, R-H03 survivors | The corrected mutation run (47/49) | **Fixed** with two stronger tests. The H-03 test had been silently shadowed by a Mocha stub |
| F-APP-13 | The hybrid run (every assessment was `missing_information: conversion`) | **Fixed** and tested |
| UI-01 | The browser check | **Fixed** and tested |
| Backfill count | The real backfill run printed "synced 2 rates" for 136 stored rows | **Fixed**: it counts stored rows |
| H-05 | The real backfill run | **Open**: the shared importer carries values forward with no age limit |
| O15 (oracle) | Oracle self-mutation | **Fixed** in the oracle's own tests |

## 4. What was not done

See `ZAKAT_REMAINING_BLOCKERS.md`:

- religious questions C-06, C-07, C-10, C-16, C-22, C-23 and C-26;
- the bank sandbox (BANK-01);
- licensed spot prices (MD-01);
- the CBJ peg (MD-02);
- H-05;
- the Dar al-Ifta primary source;
- UI-02 and UI-03.
