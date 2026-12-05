# Zakat — Security and Data-Handling Verification

Date: 2026-12-05. Scope: the changes on `fix/zakat-verification-repairs` since b0d61ccb6.

| Check | Method | Result |
|---|---|---|
| Secrets in the branch diff | `git diff b0d61ccb6 HEAD`, added lines matched for key, secret, token, password, `PLAID_*` and `TWELVE_DATA_API_KEY` assignments | **None found** |
| Credentials files tracked | `git ls-files` for `.env*` | Only `.env.example`, `.env.local.example` and `.env.test.example` (templates). `.env.local` is not tracked |
| Provider data in the repository | Files added in the branch, checked for csv/json/raw data | **None.** The raw Yahoo, Bank of Israel, ECB, Swissquote and Frankfurter files stay in `Zakat_in_Sure/8_Real_Market_Data/raw/`, outside the repository |
| Personal financial data | Test and verification data | All synthetic. The hybrid run uses an invented household. The UI check used the seeded demo user. No real bank data was accessed |
| Bank credentials and transfers | — | No bank or aggregator request was made; no credential was created; no transfer was initiated (`ZAKAT_BANK_API_CAPABILITY_REPORT.md`) |
| Brakeman, on the Zakat models, views, controllers, the rates job, the rake task and the assistant function | `bin/brakeman -q --only-files …` | **1 weak warning** (Dynamic Render Path) in `app/views/zakat/account_settings/edit.html.erb:8`. The file is **unchanged on this branch**. It renders a `DS::Alert` component object, so this is a false positive |
| Privacy masking | Browser check of `<main>` on `/zakat/calculator` and `/zakat/hawl` | 71 and 52 money values, **0** outside `.privacy-sensitive`. The new `_result_detail` partial wraps the estimate and the range in `privacy-sensitive` |
| i18n | Changed views scanned for literal text; pages scanned for "translation missing" | All new strings go through `t()` in `config/locales/views/zakat/en.yml`. No missing translations rendered |
| Input validation on imported rates | `Zakat::RateImport` | Rows with a bad date, a future date, a non-positive value or an invalid rate are **rejected and reported**, never corrected. Pair codes must be 3 letters. Covered by `rate_import_test.rb` (4 tests) |
| Network calls | Market-data fetches | Keyless public endpoints only, generic User-Agent, no personal data in URLs (`ZAKAT_MARKET_DATA_PROVIDER_REPORT.md`) |
| Assistant output (`get_zakat_summary`) | Code review | Returns `zakat_due` only for a definitive status, plus the status, blockers and bounds. No account numbers or credentials |

## Data-integrity finding with a security flavour (open): H-05

The app-wide `ExchangeRate::Importer` fills every day up to `end_date` with the last observation carried forward, with no age limit. During a provider outage, a stale price is stored under fresh dates. `Zakat::RateHistory`'s 7-day staleness rule (H-02) cannot tell such rows apart. See `ZAKAT_REMAINING_BLOCKERS.md` H-05.
