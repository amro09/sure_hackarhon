# Zakat — Real Data Evidence

Date: 2026-12-05. Data fetched 2026-12-04T23:59:37Z. Providers and endpoints are listed in `ZAKAT_MARKET_DATA_PROVIDER_REPORT.md`.

**These are real observations, not invented values.** Each one can be traced to a raw provider file with a SHA-256 sum (§4). The metal prices are COMEX front-month futures closes, a proxy for spot. They are not the LBMA benchmark.

## 1. Spot dates requested by the spec

Rules used in the table:

- Nisab = 85 g of gold, or 595 g of silver, at 1 troy oz = 31.1034768 g.
- On a non-trading day the latest earlier observation is used. It is marked "carried", and is within the app's 7-day staleness limit.
- USD/JOD is the Bank of Israel same-day cross. EUR/USD is the ECB rate.

| Date | Day | Gold USD/oz (observed) | Silver USD/oz | Gold Nisab USD | Silver Nisab USD | USD/ILS (BoI) | USD/JOD | EUR/USD (ECB) | Gold Nisab ILS | Gold Nisab JOD | Silver Nisab JOD |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 2023-01-03 | Tue | 1,846.10 | 24.059 | 5,045.05 | 460.24 | 3.532 | 0.709836 | 1.054496 | 17,819.11 | 3,581.15 | 326.70 |
| 2024-01-02 | Tue | 2,073.40 | 23.733 | 5,666.22 | 454.01 | 3.618 | 0.709328 | 1.095602 | 20,500.37 | 4,019.21 | 322.04 |
| 2024-06-14 | Fri | 2,349.10 | 29.402 | 6,419.65 | 562.45 | 3.723 | 0.708981 | 1.068604 | 23,900.37 | 4,551.41 | 398.77 |
| 2024-06-15 | Sat | 2,349.10 (carried from 06-14) | 29.402 | 6,419.65 | 562.45 | 3.723 | 0.708981 | 1.068604 | 23,900.37 | 4,551.41 | 398.77 |
| 2024-06-16 | Sun | 2,349.10 (carried from 06-14) | 29.402 | 6,419.65 | 562.45 | 3.723 | 0.708981 | 1.068604 | 23,900.37 | 4,551.41 | 398.77 |
| 2024-06-17 | Mon | 2,329.00 | 29.325 | 6,364.72 | 560.98 | 3.732 | 0.709074 | 1.071203 | 23,753.14 | 4,513.06 | 397.78 |
| 2024-12-25 | Wed | 2,635.50 (carried from 12-24) | 29.974 | 7,202.33 | 573.39 | 3.663 | 0.709719 | 1.039501 | 26,382.13 | 5,111.63 | 406.95 |
| 2025-01-02 | Thu | 2,669.00 | 29.622 | 7,293.88 | 566.66 | 3.650 | 0.709979 | 1.032098 | 26,622.66 | 5,178.50 | 402.32 |
| 2025-12-31 | Wed | 4,341.10 | 70.134 | 11,863.42 | 1,341.64 | 3.190 | 0.708983 | 1.175005 | 37,844.30 | 8,410.97 | 951.20 |
| 2026-02-23 | Mon | 5,225.60 | 86.523 | 14,280.59 | 1,655.16 | 3.123 | 0.708983 | 1.178398 | 44,598.28 | 10,124.70 | 1,173.48 |
| 2026-12-04 | Fri | 3,820.10 | 46.500 | 10,439.62 | 889.53 | 3.291 | 0.708916 | 1.080100 | 34,356.79 | 7,400.81 | 630.60 |
| 2026-12-05 | Sat | 3,820.10 (carried from 12-04) | 46.500 | 10,439.62 | 889.53 | 3.291 | 0.708916 | 1.080100 | 34,356.79 | 7,400.81 | 630.60 |

Machine-readable form: `8_Real_Market_Data/spot_dates.json`.

## 2. Independent spot check (2026-12-04)

The Swissquote mid quotes at 22:00 UTC were XAU 3,794.915 and XAG 46.315. The COMEX closes are 0.66% and 0.40% higher. With Swissquote spot, the gold Nisab is 10,370.80 USD, against 10,439.62 USD from COMEX. Every Nisab in §1 therefore carries an uncertainty of about 1% from the choice of price basis.

## 3. Dar al-Ifta Nisab of 7,000 JOD

### What was found

Two news reports of the Palestinian Dar al-Ifta / Supreme Ifta Council announcement for 1447 AH, both dated 2026-02-22:

- <https://www.alwatanvoice.com/arabic/news/2026/02/22/1552460.html>
- <https://pnn.ps/news/720166>

They report a Nisab of 85 g of 24k gold at 83 JOD/g = 7,055 JOD, announced as **7,000 JOD**, and say the figure changes with the price of gold.

### What could not be fetched

- The Maan report (<https://www.maannews.net/news/2156584.html>) answered 403.
- darifta.ps was reachable, but its news archive has no copy of the announcement.

**The primary source is therefore not verified.** The figure rests on two secondary reports that agree with each other.

### Check against real prices

| Quantity | Value |
|---|---|
| 24k gold on 2026-02-20 (last trading day before the 2026-02-22 announcement), COMEX-derived, in JOD | 115.82 JOD/g → 85 g = **9,845 JOD** |
| Same on 2026-02-23 (next trading day) | 119.11 JOD/g → 85 g = 10,124.70 JOD |
| Average of COMEX-derived JOD/g, 2025-03-01..2026-02-10 (228 days) | 84.85 JOD/g (2.2% above 83) → 85 g = 7,212 JOD |
| When the series first reaches 83 JOD/g | 2025-09-05 (83.28). Monthly means: 2025-08 77.97, 2025-09 84.53, 2025-10 93.12 |

**Finding:** the 7,000 JOD figure matches a gold price from several months **before** the announcement, or roughly the year's average. It is about 29% below the spot Nisab on the announcement date.

A user who relied on 7,000 JOD on 2026-02-23 would count wealth between 7,000 and 9,845 JOD as above Nisab. With the market price it is below Nisab.

The app does **not** use a fixed JOD Nisab. It computes the Nisab from the dated price, following rulebook v2. A different basis (an announced Nisab, an annual average) is a methodology choice that is **not** in the rulebook. It is recorded as question Q-NISAB-ANNOUNCED in `ZAKAT_REMAINING_BLOCKERS.md`, and is not implemented.

## 4. Provenance

The raw files are in `Zakat_in_Sure/8_Real_Market_Data/raw/`. They are not in the repository, because of provider terms.

| File | SHA-256 |
|---|---|
| boi_RER_EUR_ILS.csv | 10820d784d66f6b21eeb67b96d540acafd7af4f94b85e2e17e70c68eb9eb2a6a |
| boi_RER_JOD_ILS.csv | aec4649e8c34e38163228e5f374e4f54c9f59b3975bfb1f5d817cc54c689b504 |
| boi_RER_USD_ILS.csv | 938d91a5d891c6397aba964b2c37cd2d15fe6d1d34c43f358ecf406c5f0780c8 |
| frankfurter_USD.json | 8665aa4ea1057fe20589a7f3b0addcd7b9d36d9d1ded2bce3a26a491d0c69f5b |
| freegoldapi_latest.json | 8bbd5ef2dd3793a5f19a8232fb92372c67b467500cd4c2e6b515b42a5052f799 |
| swissquote_XAG_USD.json | 88ace368db58f3a64aa83c2edfbd9df00c580cd78c387bbd5494fc57686b43c3 |
| swissquote_XAU_USD.json | ea87ea2e874719ad95e66b1b970f856144630d8e89a497bd5a5ef048ddd00d4c |
| yahoo_GC.json | d755d311635e40f68b28d49e9f53769cc166c553649ac69d462a5ae5b5656b46 |
| yahoo_SI.json | e4a8b88065743feb0f3339168d694d260827da4ef03c8ecdcddad09001cbd820 |
