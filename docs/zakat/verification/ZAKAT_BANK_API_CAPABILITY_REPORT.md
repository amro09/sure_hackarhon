# Zakat — Bank API Capability Report

Date: 2026-12-05. Method: reading the code of branch `fix/zakat-verification-repairs`:

- `app/models/provider/*`
- `app/models/*_item*`
- `app/models/balance/*`

**No request was sent to any bank or aggregator.** No credential was created, entered or used.

## 1. What Zakat needs from a bank connection

| Need | Why | Where the app reads it |
|---|---|---|
| Daily end-of-day balance history for the whole Hawl and the days just before it | Hawl continuity (ALG-HAWL-01/02), the opening check (F-APP-02), the lowest balance and FIFO/LIFO bounds (F-APP-09) | `balances` rows; `Zakat::HawlTracker#totals_on`, `Zakat::AssetCollector#add_hawl_floor` |
| Signed balances (overdrafts negative) | An overdraft is a debt, not wealth (F-APP-03) | `AssetCollector#overdraft_item` |
| Each account's currency | Conversion with dated rates (`Zakat::RateHistory`) | `accounts.currency` |
| Loan instalments and card statement amounts | Suggestions for the amount currently due on a debt | `AssetCollector` currently-due suggestions |

Sure does not fetch balance history as such. It **materialises** the history from the current balance and the transactions (`Balance::Materializer` with its forward and reverse calculators). The history Zakat can use is therefore limited by how far back each provider returns transactions.

## 2. Providers in the code base

| Provider | Region (from the API host and docs link in the code) | Transaction history requested by the code | Sandbox host in the code | Configured here |
|---|---|---|---|---|
| Plaid | US/CA/EU/UK | `MAX_HISTORY_DAYS` = 730 (90 in development) | Plaid environment setting | **No** (no PLAID_* keys) |
| SimpleFIN Bridge | US | `start-date` parameter, limited by the provider | none | **No** access URL (only debug and pending flags) |
| Enable Banking | EU/Nordics (PSD2) | per consent | none | **No** |
| TrueLayer | UK/EU | per consent | `api.truelayer-sandbox.com` | **No** |
| Mercury | US | `start` parameter | `api-sandbox.mercury.com` | **No** |
| Brex | US | `posted_at_start` | `api-staging.brex.com` | **No** |
| Wise | multiple regions | — | `api.wise-sandbox.com` | **No** |
| Lunch Flow, Akahu (NZ), Up (AU), Monobank (UA), Fio (CZ) | as named | limited by the provider | none | **No** |

**No provider in the code base targets banks in Palestine or Jordan.** This finding comes from the hosts and documentation links in the code. Coverage was not checked by sending requests.

## 3. Sandbox tests

| Step | Result |
|---|---|
| Find sandbox credentials in the environment | **None.** `.env.local` holds no bank credential for any provider |
| Create a sandbox account (Plaid, TrueLayer, Mercury, Brex, Wise) | **NOT DONE: BLOCKED.** Creating an account or a key needs the owner's approval, which was not given. Nothing was registered |
| Use a demo credential published by a provider | **NOT DONE.** Not authorised in this task |
| Sandbox requests executed | **0** |

**Blocker BANK-01:** there is no sandbox credential. To unblock it, the owner creates a sandbox key (Plaid Sandbox is free) and puts it in `.env.local`, never in the repository. Then follow `ZAKAT_BANK_INTEGRATION_TEST_RESULTS.md` §3.

## 4. Capability for each Zakat need (from the code)

| Need | Plaid | SimpleFIN | Enable Banking / TrueLayer | Manual entry or CSV import |
|---|---|---|---|---|
| At least one Hijri year (354/355 days) of history, plus the days before the start | Yes in production (730 days); **no in development (90 days)** | Depends on the bank, often 90 days | Depends on the consent; PSD2 is typically 90 days without re-authentication | Yes, if the user imports statements |
| Signed balances | Yes (normalised by account type) | Yes | Yes | Yes |
| Instalment and statement amounts | Liabilities endpoint (credit, student, mortgage) | No | Varies | Manual |

**What this means for Zakat:** with 90 days of history the Hawl cannot be confirmed day by day. The repaired app then reports `insufficient_history` with an estimate and the blocker `history_before_start_unknown` or `price_or_rate_gaps`. It never shows a definitive amount in that case (F-APP-07).

## 5. What mocked tests prove

The app's provider tests use VCR recordings and mocks. **A mocked test is not proof that a real bank API works.** No such claim is made here.
