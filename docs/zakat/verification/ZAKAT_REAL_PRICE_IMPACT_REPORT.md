# Zakat — Real-Price Impact

Date: 2026-12-05.

The earlier verification used synthetic prices: gold 100 USD/g (Nisab 8,500 USD) and silver 1 USD/g. This report shows what changes with the real prices of `ZAKAT_REAL_DATA_EVIDENCE.md`.

## 1. The Nisab moves a lot

| Date | Gold Nisab (USD, real) | vs synthetic 8,500 |
|---|---|---|
| 2023-01-03 | 5,045.05 | −40.6% |
| 2024-06-14 | 6,419.65 | −24.5% |
| 2025-01-02 | 7,293.88 | −14.2% |
| 2025-12-31 | 11,863.42 | +39.6% |
| 2026-02-23 | **14,280.59** | +68.0% (peak) |
| 2026-12-04 | 10,439.62 | +22.8% |

Gold rose **2.8×** in the range: 1,846 USD/oz to 5,226. Silver rose from 24 to 87 USD/oz, then fell back to 46.5. A fixed Nisab figure, or a stale price, therefore misclassifies households near the threshold. Adversarial scenario ADV-U01 shows this:

- 10,000 USD held constantly through 2025 was **above** Nisab when the Hawl began on 2025-01-02 (Nisab 7,294);
- it is **below** Nisab at the anniversary (11,863).
- Result: BELOW_NISAB for every school; ADV-U02 (12,500) is due.

## 2. The same household, synthetic vs real prices (hybrid run)

The household is synthetic (`hybrid_e2e_test.rb`):

- a JOD profile;
- a USD salary account with monthly spending and salary;
- JOD savings with a 5-day dip;
- an ILS wallet;
- 50 g of 21k gold.

FX is real in both runs (Bank of Israel, ECB). Only the metal prices differ. The Hawl starts 2025-01-02; the anniversary is 2025-12-22.

| School | Synthetic metals (gold 70.89 JOD/g) | Real metals (gold 101.87 JOD/g) |
|---|---|---|
| Nisab (JOD) | 6,025.78 | **8,658.72** |
| Palestinian Dar al-Ifta | due **351.37** (net 14,054.94) | due **385.25** (net 15,410.13) |
| Hanafi | due 351.37 | due 385.25 |
| Maliki | requires_review, 145.32–230.39 | requires_review, **179.20–264.27** |
| Shafi'i | requires_review, 67.78–152.85 | requires_review, 67.78–152.85 |
| Hanbali | requires_review, 145.32–230.39 | requires_review, 179.20–264.27 |

Reading:

- **Wealth.** The gold coins are worth 1,355.20 JOD more at the real price: 50 g × 0.875 × (101.8673 − 70.8916). Where they are combined with cash (Palestine, Hanafi, Maliki, Hanbali), the amount due rises by exactly 2.5% of that, **33.88**. This holds for the Palestine/Hanafi amount and for each Maliki/Hanbali bound, which confirms that only the metal price differs between the runs.
- **Shafi'i is unchanged.** It tests gold separately: 50 g is below 85 g, so no Zakat on the gold. Its cash pool is above the real Nisab too.
- **The Nisab is 44% higher.** No school's status flips for this household, but a household with net wealth between 6,026 and 8,659 JOD would move from due to below Nisab.
- **Range statuses.** The `requires_review` results (spending order unknown, F-APP-09) are the same under both price sets. They come from the cash history, not from prices.

## 3. The price source changes the answer

On the same day, the sources disagree:

| 2026-12-04 | Gold USD/oz | Gold Nisab USD |
|---|---|---|
| COMEX front-month close (Yahoo) | 3,820.10 | 10,439.62 |
| Swissquote spot mid, 22:00 UTC | 3,794.92 | 10,370.80 |
| Frankfurter v2 (the app's configured provider in development) | 3,691.54 | 10,088.45 |

**Gap between sources.** Over 1,030 common days, COMEX vs Frankfurter v2 has a median gap of 0.60% for gold. But on 113 days (gold) and 331 days (silver) the gap is above 2%.

**Volatile days.** On 2026-01-30, gold was 4,745 on COMEX against 5,328 on Frankfurter, a 10.9% gap; for silver the gap was 32%. Frankfurter's metal price for day D tracks the COMEX close of the **previous** trading day. Its median absolute difference is 0.59% against the previous day versus 0.81% against the same day.

**Consequence.** On a volatile anniversary, the choice of source and fixing time can move the Nisab by more than 10%. The rulebook does not say which price, or which time of day, defines the Nisab. That is question Q-PRICE-BASIS in `ZAKAT_REMAINING_BLOCKERS.md`.

## 4. The Dar al-Ifta 7,000 JOD figure

See `ZAKAT_REAL_DATA_EVIDENCE.md` §3. Against real prices:

- 7,000 JOD matches a gold price of about 83 JOD/g. That was the market from 2025-09-05.
- The spot Nisab on the announcement date (2026-02-20 close) was 9,845 JOD.

Adversarial scenarios ADV-T01..T04 apply 7,000 JOD against the real spot Nisab:

| Scenario | Date | Result |
|---|---|---|
| ADV-T01 | 2025-01-02 | 7,000 JOD is **above** the spot Nisab: due, 246.49 |
| ADV-T02 | 2025-12-31 | **below** the spot Nisab |
| ADV-T03 | 2026-02-23 | **below** |
| ADV-T04 | 2026-12-04 | **below** |

So the announced figure and the computed Nisab disagree on whether the same wealth is Zakatable, on three of the four dates.

## 5. Silver basis

ADV-S01..S06 hold cash exactly at 595 g of silver at the real price on six dates. Because the gold Nisab is far higher, `lower_of_two` (silver) makes these households due, while the gold-basis policies (ps_local) report BELOW_NISAB. With real prices, the gap between the two bases is:

- 10.9× on 2023-01-03 (5,045 vs 460 USD);
- 11.7× on 2026-12-04 (10,440 vs 890).

The choice of basis (open conflict C-06) therefore decides most borderline cases.
