# Zakat — Demo Verification Script

Date: 2026-12-05. These steps reproduce, on a local checkout of `fix/zakat-verification-repairs`, what this round verified. Each step names its expected result.

## 1. Automated suites

```
bin/rails test test/models/zakat test/controllers/zakat test/controllers/zakat_controller_test.rb \
  test/controllers/api/v1/zakat test/models/assistant/function/zakat_tools_test.rb \
  test/mailers/zakat_mailer_test.rb test/jobs/zakat_reminders_job_test.rb
```

**Expected:** 0 failures, 0 errors. The final run on 2026-12-05 had 293 runs; see `ZAKAT_REGRESSION_TEST_RESULTS.md`.

The scenario tests freeze the clock at 2026-12-04 with `travel_to`, so they pass on any later date.

## 2. Hybrid end-to-end run (synthetic household, real prices)

```
ZAKAT_SERIES=<8_Real_Market_Data/series> ZAKAT_OUT=<dir>/hybrid_out.json \
  PARALLEL_WORKERS=1 RAILS_ENV=test bin/rails test <8_Real_Market_Data/hybrid_e2e_test.rb>
```

**Expected:** 2 runs, 42 assertions, 0 failures. `hybrid_out_real.json` shows:

- Palestine/Hanafi **due 385.25 JOD**;
- Maliki/Hanbali **requires_review 179.20–264.27**;
- Shafi'i **67.78–152.85**;
- Nisab **8,658.72 JOD** on 2025-12-22;
- `equivalence` true for all 5 schools.

## 3. Rate import and backfill

```
bin/rails "zakat:rates:import[series/XAU_USD_per_oz_comex_GC.csv,XAU,USD,per_ounce]"
```

**Expected:** on an empty table, inserted + replaced = 1,028 (the file's rows), range 2022-11-01..2026-12-04. This count was not run against a real database in this round; the hybrid run imported the same file inside a test transaction.

```
bin/rails "zakat:rates:backfill[2026-11-01,2026-12-04]"
```

**Expected:**

- with the Frankfurter provider (development): "N stored rows for these pairs and dates";
- without a provider: "BLOCKED: no_exchange_rate_provider_configured".

## 4. In the browser (development server)

1. Sign in with the seeded demo user (`Demo::Generator`). Open **Zakat**, then the settings.
2. Choose:
   - Palestinian Dar al-Ifta, gold Nisab, USD;
   - gold 122.82 and silver 1.495 per gram, dated today;
   - Hawl start 2025-12-01.
   Save.
3. **Dashboard.** Expected: "Estimated Zakat: **Unknown** — Missing information; the amount is not final". No number is shown next to a non-definitive status.
4. **Calculation.** Expected:
   - the list of missing inputs, including the overdrawn savings account as a debt;
   - "Your balances start on … the start of your Hawl is estimated".
5. **Hawl.** Expected: status "**Period ended; not verified**". Before the UI-01 fix it read "Due now / The Hawl is complete".
6. Turn on privacy mode. Expected: every amount is masked.

## 5. Mutation evidence

- App mutants: `7_Mathematical_Verification/mutation/app_mutants_repaired.py ~/sure-mutation` (a clean worktree at the commit under test). Expected: every mutant KILLED, and the control CTRL-NOOP SURVIVED (`control_valid: true`).
- Oracle: `python3 -I test_oracle_units.py`. Expected: 3 PASS.
