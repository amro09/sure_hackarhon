# Zakat — Historical Reconstruction (Hybrid End-to-End)

Date: 2026-12-05.

- Harness: `Zakat_in_Sure/8_Real_Market_Data/hybrid_e2e_test.rb`.
- Outputs: `hybrid_out_real.json` and `hybrid_out_synthetic.json`.

**HYBRID.** The bank history is **synthetic**: an invented household, with balances inserted as a sync would store them. The market data is **real**: COMEX gold and silver, Bank of Israel USD/JOD and USD/ILS, ECB EUR/USD. It is imported with the app's own `Zakat::RateImport` and read by the app's own `Zakat::Calculator` and `Zakat::HawlTracker`. No real bank was contacted (BANK-01).

## 1. Household

| Item | History |
|---|---|
| Profile | JOD, gold Nisab, Hawl start 2025-01-02 (Hijri anniversary **2025-12-22**) |
| Salary account (USD) | 6,000 on 2025-01-01; −1,200 on the 10th and +1,500 on the 25th of each month, through 2026-11 |
| Savings (JOD) | 3,000; dip to 500 on 2025-08-01, back to 3,000 on 2025-08-06 |
| Wallet (ILS) | 10,000 |
| Gold coins (manual) | 50 g, 21k (0.875) |

## 2. Runs

| | Count |
|---|---|
| Price sets | 2: real, and synthetic gold 100 USD/g (FX real in both) |
| Schools | 5 |
| Assessment dates per school | 3: the anniversary 2025-12-22; 30 days later (2026-01-21); 2026-12-04 |
| Assessments | **30** |
| Assertions | 42: the result contract on every assessment, plus equivalence. All passed |

## 3. Results with real prices

| School | Status | Amount | Assessed on |
|---|---|---|---|
| Palestine | due | 385.25 JOD | 2025-12-22 |
| Hanafi | due | 385.25 | 2025-12-22 |
| Maliki | requires_review (spending_order_unknown) | 179.20–264.27 | 2025-12-22 |
| Shafi'i | requires_review | 67.78–152.85 | 2025-12-22 |
| Hanbali | requires_review | 179.20–264.27 | 2025-12-22 |

- **Nisab** on the anniversary: 85 g × 101.8673 JOD/g = 8,658.72 JOD. The gold price is the 2025-12-22 stored observation (via USD).
- **Continuity:** no unknown day and no break. The 5-day savings dip did not take the household below Nisab.
- **Hand checks:**
  - Palestine/Hanafi: 2.5% × 15,410.13 = 385.25.
  - The Maliki upper bound minus the Shafi'i upper bound = 111.42 = 2.5% × the gold coins (43.75 g × 101.8673 = 4,456.70 JOD). The coins are combined with cash in Maliki but tested separately, and below 85 g, in Shafi'i.

## 4. Recalculation equivalence

For every school and both price sets, the assessment requested on 2026-01-21 (30 days after the anniversary) is **identical** to the one requested on the anniversary: same status, amount, bounds, Nisab, net wealth, blockers, continuity and `assessed_on` (2025-12-22). This is F-APP-06: a past anniversary is assessed at its own date and prices, not at today's.

The 2026-12-04 request gives the same answer too. The second Hawl (2025-12-22 → 2026-12-11) is not complete yet, so the latest completed Hawl is still the first.

## 5. Defect found by this run: F-APP-13 (fixed)

**First run.** Every assessment was `missing_information` with the blocker `conversion`.

**Cause.** `AssetCollector#convert` used `Money#exchange_to`, which looks up the exact pair or calls the provider. With only USD/ILS and USD/JOD stored (as a central-bank import gives them) and no provider, ILS and USD accounts in a JOD profile could not be valued. The Hawl scan could value them through `RateHistory`.

**Fix.** `convert` reads `Zakat::RateHistory` first (as of the date: direct, inverse, via USD), then falls back to `exchange_to`.

**Test.** VRT "F-APP-13" fails before the fix (value nil) and passes after it (709 JOD for 3,600 ILS at USD/ILS 3.6 and USD/JOD 0.709).

## 6. Limits

- The household is synthetic. Real bank histories (gaps, pending transactions, re-synced balances) were not available (BANK-01).
- Prices are COMEX futures closes, not a licensed spot benchmark (MD-01).
