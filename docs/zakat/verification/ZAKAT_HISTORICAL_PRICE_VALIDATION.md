# Zakat — Historical Price Validation

Date: 2026-12-05.

**Question.** Does the app read historical prices and rates as they were on each day, with no look-ahead, no unbounded carry-forward, and no use of today's price for past days?

## 1. Rules implemented (rulebook v2 / H-01..H-04)

| Rule | Implementation | Test |
|---|---|---|
| As-of lookup: the latest stored observation on or before the day, never a later one | `Zakat::RateHistory#on` | VRT "H-02: stored rates are read as of the day"; "H-02: an observation dated after the requested day is never used" |
| Staleness limit: 7 days (`ZAKAT_RATE_MAX_AGE_DAYS`); older means unknown | `RateHistory`, `MetalPrices#usable_date?` | VRT "H-02 … 9 days old is beyond the limit"; "a live observation older than the staleness limit is reported stale" |
| Pair resolution: direct, then inverse, then through USD (each leg fresh) | `RateHistory` | hybrid run (USD/JOD, USD/ILS, XAU/USD → JOD); VRT "F-APP-13" |
| A manual price applies only from the day it was entered, for 31 days | `MetalPrices#manual_applies?` | VRT "H-01" |
| Today's live price is used for today only; past days without a stored price are unknown | `HawlTracker#day_price_fallback` | VRT "H-03" (the provider would answer for past days; the result stays `insufficient_history`) |
| The suggested Hawl start compares each past day with that day's Nisab | `HawlTracker#compute_suggested_start` | `hawl_tracker_test.rb` "H-04" |
| Account currencies are valued with the same stored-rate lookup as the scan | `AssetCollector#convert` (new, F-APP-13) | VRT "F-APP-13" |

## 2. Real-data checks

| Check | Result |
|---|---|
| Daily series imported through `Zakat::RateImport` in the hybrid run | FX: USD/JOD 1,004, USD/ILS 1,004 and EUR/USD 1,047 rows inserted, i.e. each full series (recorded in `hybrid_out_*.json`). The metal imports were not counted in the output; the 2025-12-22 gold observation was read back |
| Weekend and holiday days (e.g. 2024-06-15/16, 2024-12-25) | Resolved to the latest earlier observation (06-14, 12-24), 1–2 days old, within the limit |
| The 2026-12-05 assessment (Saturday) | Uses the 2026-12-04 observation, 1 day old |
| Two independent FX sources (Bank of Israel vs ECB), 997 common days | USD/ILS mean difference 0.13%, max 0.98% |
| Three metal sources on 2026-12-04 (COMEX, Swissquote spot, Frankfurter v2) | 3,820.10 / 3,794.92 / 3,691.54 USD/oz: a spread of 3.4% |
| Frankfurter v2 vs COMEX over 1,030 days | Median gap 0.60% (gold). Frankfurter tracks the previous trading day's COMEX close. Gaps above 10% occur on volatile days (2026-01-30) |
| Day labels of the Yahoo bars | A normaliser defect (fixed EST offset) shifted DST days by one; fixed with the exchange time zone. The spot values were verified after the fix |

## 3. Provider backfill in development (real requests)

`bin/rails "zakat:rates:backfill[2026-11-01,2026-12-04]"` ran against the configured provider (Frankfurter v2, keyless). It wrote 34 daily rows for each of XAU/USD, XAG/USD, EUR/USD and GBP/USD (136 rows). Afterwards, `Zakat::RateHistory` resolved 2026-11-28 from a stored row.

**Weekend rows.** The 34 rows include weekends. They come from the provider's own weekend values and from the importer's gap-fill.

## 4. Open problem: H-05 (provider gap-fill defeats the staleness limit)

**Problem.** `ExchangeRate::Importer#import_provider_rates` (app-wide, not Zakat code) writes a row for **every** date up to `end_date`. Each date gets the last observation carried forward, with **no age limit**. If the provider returns nothing for three weeks, three weeks of rows carry the old price under new dates. `Zakat::RateHistory` cannot tell a carried row from an observation, so the 7-day limit holds for imported files but not for provider-synced rows.

**Options.** Each needs an owner decision, and some need a migration:

1. Add an `observed_on` (or `carried`) column to `exchange_rates` and set it in the importer.
2. Store Zakat's observations in their own table, written only with provider data as returned.
3. Cap the importer's carry-forward at the staleness limit for metal pairs.

**Status.** Not fixed. The specification forbids silent schema changes, and the importer is shared with the rest of the app.
