# Zakat — Price and Rate Data: Import, Backfill and Daily Update

Date: 2026-12-05.

The Hawl scan reads **stored, dated** rates from the `exchange_rates` table, through `Zakat::RateHistory`. A day counts as known when a rate from that day, or from up to `ZAKAT_RATE_MAX_AGE_DAYS` days earlier (default 7), is stored. Otherwise the day is unknown. Today's price is never used for past days.

Three ways fill the table:

| Way | When | Needs |
|---|---|---|
| `zakat:rates:import` (CSV) | Historical data you already hold (licensed files, central-bank downloads) | A CSV file |
| `zakat:rates:backfill` | Historical data from the configured provider | `TWELVE_DATA_API_KEY` (or another configured `ExchangeRate` provider) |
| `ZakatRatesJob` (daily, 23:30, `config/schedule.yml`) | Keeping the last 10 days current | Same provider |

## 1. CSV import

The CSV must have a header line. Columns are `date` and `value`; any further column, such as `source`, is ignored. The `series/*.csv` files built by `normalize_market_data.py` have this shape.

```
date,value,source
2026-12-04,3820.10,COMEX GC close
```

Run:

```
bin/rails "zakat:rates:import[path/to/file.csv,XAU,USD,per_ounce]"
```

| Argument | Meaning |
|---|---|
| `file` | path to the CSV |
| `from`, `to` | 3-letter codes; the rate converts 1 `from` into `to`. Gold is XAU, silver is XAG |
| `unit` | `per_ounce`: metals per troy ounce, as stored. `per_gram`: multiplied by 31.1034768 before storing. `rate`: plain FX rate, the default |

**What is checked.** Every row must have an ISO date no later than today and a positive, valid rate. A row that fails is **rejected and reported**, with its line, date and reason (`bad_date`, `future_date`, `bad_value`, `invalid_rate`); it is never corrected.

**What is never done.** No interpolation. A day with no row stays empty.

**Existing rows.** A row for the same pair and date is replaced. The output counts `inserted` and `replaced`.

The hybrid end-to-end run (`hybrid_e2e_test.rb`) calls `Zakat::RateImport` directly on these files. On a real database, the equivalent commands are:

```
bin/rails "zakat:rates:import[series/XAU_USD_per_oz_comex_GC.csv,XAU,USD,per_ounce]"
bin/rails "zakat:rates:import[series/XAG_USD_per_oz_comex_SI.csv,XAG,USD,per_ounce]"
bin/rails "zakat:rates:import[series/USD_ILS_boi.csv,USD,ILS,rate]"
bin/rails "zakat:rates:import[series/USD_JOD_boi_cross.csv,USD,JOD,rate]"
bin/rails "zakat:rates:import[series/EUR_USD_ecb.csv,EUR,USD,rate]"
```

`Zakat::RateHistory` finds a rate in this order:

1. the pair as stored;
2. the inverse pair;
3. through USD.

So XAU/USD plus USD/JOD is enough to price gold in JOD.

## 2. Backfill from the provider

```
bin/rails "zakat:rates:backfill[2025-01-01]"
bin/rails "zakat:rates:backfill[2025-01-01,2025-12-31]"
```

The pairs come from every Zakat profile: gold and silver in the profile's currency, plus each account currency into the profile currency. With no provider configured, the task prints `BLOCKED: no_exchange_rate_provider_configured` and writes nothing. That is the state of this environment, because there is no Twelve Data key.

## 3. Daily update

`ZakatRatesJob` runs daily (`zakat_rates` in `config/schedule.yml`, cron `30 23 * * *`). It backfills the last 10 days, so a missed run is caught up. Without a provider it logs a warning and writes nothing.

## 4. Data rules

- **Do not commit provider data to the repository.** Yahoo, LBMA and Twelve Data terms restrict redistribution. Keep the files outside the repository and import them.
- **Record the price basis.** COMEX futures is not LBMA spot; see `ZAKAT_MARKET_DATA_PROVIDER_REPORT.md`.
- **After importing a long history, recalculate open Hawls.** Days that were unknown become known, so results with the status `insufficient_history` can turn definitive.
