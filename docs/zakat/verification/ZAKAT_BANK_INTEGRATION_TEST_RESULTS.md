# Zakat — Bank Integration Test Results

Date: 2026-12-05.

## 1. Summary

| Item | Count |
|---|---|
| Real bank requests | **0** |
| Sandbox requests | **0**: BLOCKED by BANK-01, no sandbox credential (see `ZAKAT_BANK_API_CAPABILITY_REPORT.md`) |
| Mocked/VCR provider tests run in this round | 0. They are outside the Zakat suites and prove nothing about the live APIs |
| Hybrid end-to-end assessments (synthetic bank history plus real market data) | 30 (2 price sets × 5 schools × 3 dates), 42 assertions, all passed; see `ZAKAT_HISTORICAL_RECONSTRUCTION_REPORT.md` |

**Status: BLOCKED.** No claim is made about real or sandbox banking.

## 2. What was tested instead, labelled as such

The Zakat side of an integration was tested with **synthetic** balance rows. They were inserted the same way a sync materialises them (the `balances` table), and cover:

- multi-currency accounts (USD, JOD, ILS);
- a dip below Nisab;
- an overdraft (`verification_regressions_test.rb`, F-APP-03);
- gaps in the history (H-02/H-03 tests).

Every hybrid run is labelled **HYBRID: synthetic bank history**.

## 3. To run once a sandbox key exists (owner action)

1. Create a Plaid Sandbox key. Put `PLAID_CLIENT_ID`, `PLAID_SECRET` and `PLAID_ENV=sandbox` in `.env.local`, never in the repository.
2. In the app, link the Plaid sandbox test institution using Plaid's published sandbox user.
3. Run the sync, then open Zakat → Hawl. Record:
   - the number of `balances` rows for each account;
   - the date of the first row;
   - whether the Hawl status is `insufficient_history` when fewer than 355 days of history exist.
4. Record the request IDs. Never record tokens.
