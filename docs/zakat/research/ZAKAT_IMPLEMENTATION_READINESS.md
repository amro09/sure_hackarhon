# Zakat implementation readiness

**4 December 2026.** Readiness levels are given honestly. Nothing here has been implemented in Sure yet, and nothing has been reviewed by a scholar.

`reference_engine.py` is a Python oracle that executes the specification. It produced the golden results, which were checked by hand against the formulas. It is *not* the Sure implementation. The golden tests therefore prove that the specification is consistent, not that the Ruby code is correct.

## 1. Policy readiness

| Policy | Religious evidence | Computational completeness | Data availability | Historical feasibility | Test coverage | Expert review outstanding | Unsupported | **Readiness** | Show as |
|---|---|---|---|---|---|---|---|---|---|
| `ps_local_v1` | Palestinian rulings (PS02, PS03, PS05, PS13, PS11) + majority view where no local ruling (labelled) | Complete for the scoped assets: every decision has an algorithm, missing-data behaviour and tests | Daily balances, FX and entries in Sure; gold price imported; weights, karat, ownership and due debts from the user | Yes: pooled date needs only daily totals | 35/35 scenarios have an expected result (1 UNDETERMINED) | Debts excluded from the hawl scan (assumption); continuous hawl and pooled date are not Palestinian rulings | company-paid zakat, stablecoins, staking, locked tokens, solar year | **READY_FOR_IMPLEMENTATION** | Calculation (default) |
| `hanafi_v1` | B2 p25–26, p30–32, Dorar; contemporary modules for modern instruments | Complete except GAP-01 (benchmark choice), GAP-03 (debt in hawl, bracketed), GAP-06 (value vs parts, bracketed) | As ps + liability daily balances + interest split | Yes: endpoints and pooled date | 35/35 | GAP-01, GAP-03, GAP-06 | as ps, minus company-paid (module) | **PARTIALLY_SPECIFIED**: executable with user confirmation | Comparison, with warning |
| `hanbali_v1` | B2 p26, p30–32 | Lots needed; FIFO/LIFO bracket; prior zakat disputed | As Han + entry-level acquisitions | Partial: acquisitions derivable, spending order not recorded | 35/35 | GAP-03, GAP-04, GAP-05, GAP-08, GAP-11 | same | **PARTIALLY_SPECIFIED** | Comparison, with warning |
| `shafii_v1` | B2 p25, p31; al-Nawawi | Separate metal pools; the cash pool is bracketed; lots | As Hnb + metal weights | Partial (as Hnb) | 35/35 | GAP-05, GAP-08, GAP-10 | same | **PARTIALLY_SPECIFIED** | Comparison, with warning |
| `maliki_v1` | B2, MOJ, K2M (research paper) | Surplus offset unresolved; lots without advance payment | As Hnb | Partial | 35/35 | GAP-02, GAP-03, GAP-05, GAP-08, GAP-11 | same | **PARTIALLY_SPECIFIED** | Educational reference only (most realistic portfolios give ranges) |
| Institutions (IIFA, MWL, AAOIFI, Kuwait Zakat House, NZF) | individual rulings | — | — | — | — | — | — | **RESEARCH_ONLY** as policies; individual rulings are used as modules | Sources, and modules inside policies |

No policy is IMPLEMENTED_AND_TESTED or EXPERT_REVIEWED.

## 2. What to build, in order

| Phase | Scope | Why |
|---|---|---|
| **1. Now (hackathon MVP)** | `ps_local_v1` end to end: ALG-CAL-01, NIS-01, POOL-01, HAWL-01, LOT-00, DEBT-01, ELIG-01 for cash, gold/jewellery, trading shares, coin crypto, personal-use and liabilities; ALG-STATUS-01; the explanation panel; Gregorian month-end snapshots | Fully specified; Sure has the data; golden tests G01–G30 under ps_local_v1 become Ruby tests |
| **2. If time remains** | `hanafi_v1` as a comparison column: HAWL-02, DEBT-02, J1 included, user benchmark choice | Clean definite numbers on the demo data (G05, G10, G12 show striking differences); no lots needed |
| **3. After the hackathon** | `shafii_v1` and `hanbali_v1` with ALG-LOT-01 and bracket display; `maliki_v1` educational page | Needs lot derivation from entries and range UI |

## 3. Implementation classes

| Can be implemented … | Items |
|---|---|
| **Immediately** | Calendar; nisab (gold_85) with stale and missing handling; purity; continuous hawl on daily totals; pooled date; cash, deposits, trading shares, trade goods; personal-use exclusion; FX; status precedence; rounding; backdated recomputation through Sure's sync |
| **With user confirmation** | Ownership fraction; gold weight and karat; jewellery purpose and excess; due debts; receivable treatment; fund fraction; pension withdrawability; crypto kind; school benchmark (school policies) |
| **Only as an estimate** | Left-censored history (`hypothetical_amount`); the ps info advance portion; historical runs using current settings (labelled) |
| **Needs further research** | GAP-01 to GAP-06, GAP-10 to GAP-14 |
| **Needs new historical tracking** | Per-lot due dates (GAP-07); zakat payments and arrears (GAP-19); historical changes to settings |
| **Must remain unsupported** | Stablecoins, staking, locked tokens; IIFA 121 look-through; debased-coin rules; solar-year and NZF-silver modules; intent and anti-evasion inference |

## 4. Release gates for `ps_local_v1`

1. All `ps_local_v1` expectations in `ZAKAT_GOLDEN_TEST_CASES.json` pass as Minitest cases.
   - G16 is excluded (UNDETERMINED).
   - The fixtures use the synthetic prices.
2. The calendar round-trips 1400–1500 AH, and the anniversary of 2025-01-01 is 2025-12-21.
3. Zero is never returned for missing price, FX, classification, ownership or due amount (G20, G23, G29b).
4. A backdated add or delete changes the result after sync (G26 → G26b, G27 → G27b).
5. Authorization: no other user's settings or balances leak into totals.
6. `docs/zakat.md` states the policy, its sources, the assumptions (debt outside the hawl scan; continuous hawl and pooled date are majority positions, not Palestinian rulings) and the gaps.
7. The v0.7 wording corrections A5 and A6 (GAP-23) are applied.
