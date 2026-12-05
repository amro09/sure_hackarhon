# Zakat — Final Verification Summary

Date: 2026-12-05. Branch `fix/zakat-verification-repairs`, from `feature/smart-zakat` at b0d61ccb6. Local commits only; nothing was pushed.

## Release gates

| Gate | Status | Why |
|---|---|---|
| Mathematical | **PASS** | The oracle passes 198/198 checks over 204 executed cases. Adversarial scenarios: 417/418 hand matches; the one miss is ADV-K03, the known two-run ordering. Property invariants: 33,594 trials, 0 failures. Oracle self-mutation: 31/34 killed, 3 equivalent. 64 combinatorial disagreements adjudicated |
| Application | **PASS**, with notes | F-APP-01..13 and H-01..H-04 are VERIFIED. 293 Rails tests, 0 failures. App mutants: 50/50 killed, control valid. Differential: 64 match, 5 expected, 0 unexpected. Notes: APP-SEP range (150 vs 150–225), UI-02, UI-03 |
| Market Data | **PARTIAL** | Real observations were obtained and cross-checked: COMEX proxy for metals, BoI and ECB for FX. Remaining: no licensed LBMA spot (MD-01), CBJ peg not sourced from CBJ (MD-02), and H-05 (the shared importer carries rates forward without an age limit) |
| Banking | **BLOCKED** | 0 real and 0 sandbox requests: no sandbox credential (BANK-01). The hybrid run uses synthetic bank history, labelled as such |
| Religious | **BLOCKED / REQUIRES_EXPERT_REVIEW** | C-06, C-07, C-10, C-16, C-22, C-23, C-26, crypto, Maliki surplus and pooled salary are left open, as instructed. No scholar answer was obtained. The scholar's identity was not invented. The Dar al-Ifta 7,000 JOD figure matches real prices (about 83 JOD/g, 2025-09-05), but its primary source was not fetched |
| Product | **PARTIAL** | The result contract, UI-01 and privacy masking were checked in the browser. Banking, religious review and licensed prices block a production release |

## Where the evidence is

| Topic | File |
|---|---|
| Per-finding status | `docs/zakat/ZAKAT_REPAIR_PROGRESS.md` |
| What changed | `ZAKAT_REPAIR_REPORT.md` |
| Test and mutation counts | `ZAKAT_REGRESSION_TEST_RESULTS.md` |
| Real market data and sources | `ZAKAT_REAL_DATA_EVIDENCE.md`, `ZAKAT_MARKET_DATA_PROVIDER_REPORT.md`, `ZAKAT_HISTORICAL_PRICE_VALIDATION.md` |
| Real-price impact | `ZAKAT_REAL_PRICE_IMPACT_REPORT.md`, `ZAKAT_HISTORICAL_RECONSTRUCTION_REPORT.md` |
| Banking | `ZAKAT_BANK_API_CAPABILITY_REPORT.md`, `ZAKAT_BANK_INTEGRATION_TEST_RESULTS.md` |
| Cases and scenarios | `ZAKAT_MATHEMATICAL_TEST_CASES.json`, `ZAKAT_ADVERSARIAL_SCENARIOS.json`, `ZAKAT_COMBINATORIAL_ADJUDICATION.md`, `ZAKAT_ORACLE_MUTATION_REPORT.md` |
| UI and security | `ZAKAT_UI_VERIFICATION_REPORT.md`, `ZAKAT_SECURITY_VERIFICATION_REPORT.md` |
| Import and demo | `ZAKAT_DATA_IMPORT_INSTRUCTIONS.md`, `ZAKAT_DEMO_VERIFICATION.md` |
| Open items | `ZAKAT_REMAINING_BLOCKERS.md` |

## What would move each non-PASS gate

- **Market Data:** a licensed LBMA or spot feed key; a CBJ source for the JOD peg; a schema decision on H-05 (an age limit or an "observed on" column for carried-forward rates).
- **Banking:** a Plaid Sandbox key in `.env.local` (owner action), then the steps in `ZAKAT_BANK_INTEGRATION_TEST_RESULTS.md` §3.
- **Religious:** answers from a named, qualified scholar on the questions in `ZAKAT_REMAINING_BLOCKERS.md`.
- **Product:** the three above, plus UI-02 and UI-03.
