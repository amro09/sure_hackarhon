# Zakat — Market Data Provider Report

Date: 2026-12-05. Data fetched 2026-12-04T23:59:37Z (UTC). Every request below was a real HTTP request: keyless, with no personal data and a generic User-Agent.

The raw files are **not** in the repository. They are in `Zakat_in_Sure/8_Real_Market_Data/raw/`, with SHA-256 sums. Reproduce them with `fetch_market_data.sh`, then `normalize_market_data.py`.

## 1. Endpoints probed

| # | Provider / endpoint | Series wanted | HTTP result | Used? | Notes |
|---|---|---|---|---|---|
| 1 | Bank of Israel SDMX: `edge.boi.gov.il/FusionEdgeServer/sdmx/v2/data/dataflow/BOI.STATISTICS/EXR/1.0/RER_{USD,JOD,EUR}_ILS` | USD/ILS, JOD/ILS, EUR/ILS | **200**, CSV, keyless | **Yes**: primary for ILS and JOD | Official representative rates, published on Israeli business days. USD/JOD is the same-day cross RER_USD_ILS / RER_JOD_ILS |
| 2 | ECB via Frankfurter: `api.frankfurter.dev/v1/2022-11-01..2026-12-05?base=USD&symbols=ILS,EUR` (`api.frankfurter.app` answers 301) | USD/ILS, EUR/USD | **200**, JSON | **Yes**: primary for EUR/USD; independent check of USD/ILS | ECB reference rates, published on TARGET days. The app's own fallback provider is Frankfurter |
| 3 | Yahoo Finance chart API: `query1.finance.yahoo.com/v8/finance/chart/{GC=F,SI=F}` | XAU/USD, XAG/USD | **200**, JSON, keyless | **Yes**: the only full daily metals history obtained | **COMEX front-month futures closes, not LBMA spot.** Bars are stamped at New York local midnight, so DST matters (§3). Yahoo terms restrict redistribution, so the data stays out of the repository |
| 4 | Swissquote public quotes: `forex-data-feed.swissquote.com/public-quotes/bboquotes/instrument/{XAU,XAG}/USD` | spot XAU/XAG | **200** | Yes, as an independent spot check of 2026-12-04 | Live bid/ask only; no history |
| 5 | freegoldapi.com `data/latest.json` | XAU/USD | **200** | Cross-check only | Its rows in the range come from `worldbank` and `yahoo_finance`, so it is **not independent** of #3. It ends on 2026-02-20 |
| 6 | LBMA `prices.lbma.org.uk/json/gold_pm.json`, `silver.json` | LBMA benchmark | **403** | No | Refused to scripts. LBMA prices are licensed (ICE Benchmark Administration); a licence would be needed |
| 7 | Stooq `stooq.com/q/d/l/?s=xauusd` | XAU/USD | 200, but a JavaScript bot check | No | **Not bypassed** |
| 8 | Bundesbank `api.statistiken.bundesbank.de/rest/data/BBEX3/D.XAU.USD.EA.AC.C05`, `BBK01/WT5511` | London gold fixing | **404** | No | Series keys tried do not exist; not pursued further |
| 9 | FRED `GOLDPMGBD228NLBM` | LBMA PM gold | no response (timeout) | No | The series was discontinued by FRED (LBMA licensing) |
| 10 | goldprice.org `data-asg.goldprice.org/dbXRates/USD` | spot | **403** | No | — |
| 11 | metals.live `api.metals.live/v1/spot` | spot | no response | No | — |
| 12 | Twelve Data (the app's default `ExchangeRate` provider) | XAU/XAG/FX | not called | No | **BLOCKED: no `TWELVE_DATA_API_KEY`.** A key needs an account, and possibly a paid plan for metals history. Not purchased |
| 13 | Central Bank of Jordan (JOD peg) | USD/JOD | not fetched | — | The peg is visible in the Bank of Israel cross rate (§2) |
| 14 | Frankfurter **v2** `api.frankfurter.dev/v2/rates?base=USD&quotes=XAU,XAG&from=2022-11-01&to=2026-12-05` (the app's own provider; fetched 2026-12-05 03:12 UTC) | XAU, XAG | **200**, JSON, keyless | Cross-check, and the provider for the real `zakat:rates:backfill` run in development | 1,495 daily values including weekends; 5 significant digits (USD→XAU). The value for day D tracks the **previous** trading day's COMEX close (§3) |

## 2. Coverage obtained for 2022-11-01..2026-12-05

| Series | Source | First | Last | Observations |
|---|---|---|---|---|
| XAU/USD per oz (COMEX GC) | Yahoo | 2022-11-01 | 2026-12-04 | 1,028 |
| XAG/USD per oz (COMEX SI) | Yahoo | 2022-11-01 | 2026-12-04 | 1,027 |
| USD/ILS | Bank of Israel | 2022-11-02 | 2026-12-04 | 1,004 |
| USD/ILS | ECB | 2022-11-01 | 2026-12-04 | 1,047 |
| JOD/ILS (→ USD/JOD) | Bank of Israel | 2022-11-02 | 2026-12-04 | 1,004 |
| EUR/ILS (→ EUR/USD) | Bank of Israel | 2022-11-02 | 2026-12-04 | 1,004 |
| EUR/USD | ECB | 2022-11-01 | 2026-12-04 | 1,047 |

There is no observation for 2026-12-05: it is a Saturday, and the data was fetched before any 2026-12-05 publication.

## 3. Cross-checks (`cross_checks.json`)

| Check | Common days | Mean abs. diff. | Median | Max (day) |
|---|---|---|---|---|
| USD/ILS: Bank of Israel vs ECB | 997 | 0.131% | 0.090% | 0.981% (2024-10-21: 3.736 vs 3.773) |
| EUR/USD: BoI cross vs ECB | 997 | 0.080% | 0.054% | 0.945% (2022-11-04) |
| XAU: COMEX close vs freegoldapi (**not independent**) | 286 | 0.511% | 0.471% | 1.580% |
| XAU spot (Swissquote mid 3,794.92 at 2026-12-04 22:00 UTC) vs COMEX close 3,820.10 | 1 | futures premium **0.664%** | — | — |
| XAG spot (Swissquote mid 46.315) vs COMEX close 46.50 | 1 | futures premium **0.399%** | — | — |
| USD/JOD (BoI cross) | 1,004 | min 0.7082, max 0.7103, mean 0.7092 | — | consistent with the published peg of about 0.709 |

| XAU: COMEX close vs Frankfurter v2 | 1,030 | median COMEX premium 0.60% | median abs. diff. 0.81% same day vs **0.59% previous trading day** | −10.94% (2026-01-30: 4,745.10 vs 5,327.93); 113 days above 2% |
| XAG: COMEX close vs Frankfurter v2 | 1,029 | median premium 0.08% | 1.28% same day vs **0.69% previous day** | −32.0% (2026-01-30: 78.29 vs 115.16); 331 days above 2% |

The FX sources disagree by up to 1% because their fixings are taken at different times of day (the Bank of Israel around noon Israel time; the ECB at 14:15 CET).

**Data-handling defect found and fixed during the work (in my normaliser, not in the data).** The first normalisation applied a fixed EST offset to Yahoo's timestamps. That shifted every daylight-saving-time bar one day early: 2024-06-14 appeared as 06-13, and a Sunday bar appeared. The fix converts with the exchange's zone, America/New_York. Two shortened sessions, stamped 09:30 local, keep their own date. All spot values in this folder come from the corrected run.

## 4. Fitness for Zakat

| Use | Verdict |
|---|---|
| FX (USD/ILS, USD/JOD, EUR/USD) | **Fit.** These are official sources; two independent sources agree within 1%. Imported into `exchange_rates` with `zakat:rates:import` |
| Gold/silver daily history | **Usable with a stated basis.** COMEX futures close, typically 0.3–0.7% above spot. Not the LBMA benchmark. For a production deployment, licence LBMA or configure Twelve Data with a key |
| Gold/silver for 2026-12-05 (Saturday) | Latest observation 2026-12-04, 1 day old, within the 7-day staleness limit |

## 5. Blockers

- **MD-01:** no licensed benchmark (LBMA) and no Twelve Data key. The metals series is a futures proxy. Frankfurter v2 serves metals keylessly, but with a one-day timing lag.
- **H-05:** the app's importer carries the last provider value forward with no age limit (see `ZAKAT_HISTORICAL_PRICE_VALIDATION.md` §4).
- **MD-02:** no Central Bank of Jordan fetch. The JOD peg is inferred from Bank of Israel cross rates, not from a CBJ publication.
