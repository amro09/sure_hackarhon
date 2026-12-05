# Zakat computational master specification

**Version 1.0 — 4 December 2026 — Sure / "Zakat in Sure".** This is not a fatwa. It turns the evidence register (`ZAKAT_COMPARATIVE_RESEARCH.md`, revision 2; `ZAKAT_MASTER_REFERENCE_v0.7.md`) into rules an engineer can execute without interpreting fiqh.

| File | Role |
|---|---|
| `ZAKAT_COMPUTATIONAL_MASTER_SPEC.md` | This document: audit, rule contracts, nisab, hawl and debt engines, statuses, worked examples, traceability |
| `ZAKAT_CALCULATION_ALGORITHMS.md` | Pseudocode for every `ALG-*` ID |
| `ZAKAT_POLICY_MATRIX.md` | Every decision × 5 policies, plus golden results side by side |
| `ZAKAT_SURE_DATA_REQUIREMENTS.md` | Each input mapped to Sure data |
| `ZAKAT_GOLDEN_TEST_CASES.json` | 35 scenarios × 5 policies, synthetic prices, expected results |
| `zakat_policy_schema.json` / `zakat_policies.json` | JSON Schema + 5 candidate policies (51 distinct decisions), 6 modules, 63 sources; validated, with no dangling source or test references |
| `ZAKAT_POLICY_GAPS.md` | Unresolved decisions, prioritised |
| `ZAKAT_IMPLEMENTATION_READINESS.md` | Release gates and what to ship |
| `reference_engine.py` | Executable oracle of the algorithms (Python, Decimal); it produced the golden file |

---

## 1. Audit of the existing research

### 1.1 Was "only five differences change the amount" correct?

**No.** Section 1 of the merged research listed five switches: D1, H2, J1, N4 and D4. Running the same data through the five policies (`ZAKAT_POLICY_MATRIX.md` §3) shows differences in **15 of 25 rule IDs**. They change the amount, the obligation, the due date, or whether a definite answer exists at all.

| Rule | Amount | Obligation | Due date | Inputs | History | Classification | Explanation only | Evidence in the golden set |
|---|---|---|---|---|---|---|---|---|
| N1 benchmark | ● | ● | | ● (silver price) | ● | | | G02 vs G02b: 0 vs 75 |
| N2 weights | ○ (NZF module only) | ○ | | | | | ● within the five policies | — |
| N3 purity | | | | ● (karat) | | | ● (same formula everywhere) | G04 |
| N4 combining | ● | ● | | ● (weights) | | ● (pools) | | G03 Shafi'i BELOW; G03b value vs parts; G30 |
| H1 start | | | ● | | ● | | | via H2 |
| H2 continuity | ● | ● | ● | | ● | | | G05 Hanafi DUE vs others HAWL_NC |
| H3 acquisitions | ● (due now) | | ● | ● (lots) | ● | | | G08: 1,500 vs 250 + 1,250 |
| H4 growth/income | ● | | ● | ● | | ● | | G18, G21 |
| H5 advance | ● (payable now) | ● (Maliki: not payable) | ● | | | | | G08, G21: advance vs not yet due |
| H6 calendar/rate | | | ● (all equal) | | | | ● | G01 |
| J1 customary jewellery | ● | ● | | ● | | ● | | G10: Hanafi 218.75 vs 0 |
| J2 beyond custom | ● | | | ● | | ● | | G11: 290.63 / 509.38 / range |
| J3 forbidden, white gold, gems, ETFs | ○ | | | ● | | ● | | (identical across policies) |
| D1 debt scope | ● | ● | | ● | | | | G12: 737.50 / BELOW / 750 / range |
| D2 horizon | ● | ● | | ● | | | | G12 (100,000 vs 500) |
| D3 surplus/purpose | ● (Maliki) | ● | | ● | | | | G12, G13, G30 Maliki ranges |
| D4 prior zakat | ● | | | ● | | | | G14 |
| R1 receivables | ● (now) | | ● (payable on receipt) | ● | | ● | | G15 |
| R2 wages/dowry/benefits | ○ | | ● | ● | | ● | | no school-specific verified rule beyond IIFA 143 |
| S1 shares | ● (module choice) | | | ● | | ● | | G18, G19 (ps unsupported vs schools) |
| S2 funds | | | | ● | | | | G20 (same for all policies; user input) |
| T1 trade | | | ● (Mal/Sha end-of-year) | | ● | | | G09 |
| T2 rental, personal | | | | | | | ● | G21 |
| P1 pensions | | | | ● | | ● | | G22 |
| C1 crypto | | | | ● | | ● | ● (permissibility note) | G23 |

● = verified difference in this spec. ○ = difference only through an optional module or an unverified variant.

### 1.2 Contradictions and mislabels found

| # | Where | Issue | Resolution |
|---|---|---|---|
| A1 | Merged research §1 | "Only five switches change the amount" | Replaced by §1.1 (15 rule IDs) |
| A2 | Merged §1, N4 row | ps_local_v1 "value-based" is shown as if it were the Palestinian position, but Part A N4 Palestine = NOT_FOUND | Label CONTEMPORARY_APPLICATION (MWL1 + v0.7), N4-001 |
| A3 | Merged §1, D1 Maliki "Yes, for monetary wealth" | Detail in Part B D3 says surplus non-zakatable assets offset debt first, and the hierarchy is unresolved | maliki_v1 brackets the deduction (ALG-DEBT-03) |
| A4 | Merged §1, D1 Hanbali "Yes, human debts outright" | B2 p26 «مطلقا» verified, but Part B D2 notes the deferred-debt variant was not checked in the originals | EXECUTABLE_WITH_CONFIRMATION + note (D1-040) |
| A5 | v0.7 §20 D1 | Cites "B1 p63 / B2 p138" for debt conditions; B2 p138 is the sea-wealth section (zakat al-bahr) | **Proposed correction:** cite B1 p63 only. No numerical effect. |
| A6 | v0.7 §5A "pooled cash … permitted advance payment under the majority view" | Of the three schools that give acquisitions their own hawl, the Maliki relied-upon view forbids advance payment (MOJ; Part A H5) | **Proposed correction:** "under the Shafi'i and Hanbali view; not valid under the Maliki relied-upon view". The ps_local_v1 numbers are unchanged; the explanation text changes. |
| A7 | v0.7 §3 | "Continuous hawl and pooled cash have no Palestinian ruling" is correct | Kept; ps_local_v1 tags them VERIFIED_RELIGIOUS_RULE (majority) / CONTEMPORARY_APPLICATION, never Palestinian |
| A8 | v0.7 §8 status names | PENDING_DATA, INCOMPLETE_DATA, ESTIMATE_ONLY, ESTIMATED_DUE differ from this spec | Mapping in §6. Naming only; no behaviour change. |
| A9 | Part A N1 (all four schools = REQUIRES_EXPERT_REVIEW) | A "school" policy cannot compute anything without a fiat benchmark | School policies require an explicit user choice: gold_85 or lower_of_two (N1-010). No default. |
| A10 | Part A/B J1 vs J2 | J1 says customary jewellery is exempt; J2 does not say whether "beyond custom" taxes the excess or the whole item | ps uses the user-quantified excess (PS13 + UC); the other schools bracket [none, whole item] |
| A11 | Part B R1 | "Accrues annually, payable on receipt" is not an amount due now | New output field `deferred_due_on_receipt`, kept out of `zakat_due` (G15) |

**Scholar answers (4 December 2026, source `PS-ANS`, see `SCHOLAR_ANSWERS_2026-12-04.md`).** They confirm `ps_local_v1` without changing any number:
- continuous hawl on total wealth (answer 1);
- nisab on the total of cash, metals and trade goods (answer 2, resolving A2);
- advance payment permitted when needed (answer 3);
- pensions and withheld entitlements not zakatable until received (answer 4);
- receivables included only if repayment is assured, dead debts excluded (answer 5);
- instalment debts not deducted, due debts deducted at zakat time (answer 6).

Crypto (question 4) and the surplus-asset condition were not answered.

**Baseline preserved.** `ps_local_v1` follows v0.7 decision for decision. The golden set reproduces the v0.7 examples it covers: the $8,500 nisab at $100/g, and the $30,000 cash / $500 due / $737.50 mortgage example (G12). Only A5, A6 and A8 change wording.

---

## 2. Policy model

- **A policy** is a complete, versioned set of decisions (`zakat_policies.json` → `policies[].rules[]`). Each decision has an ID, a value from an enumeration, conditions, exceptions, required inputs, dependencies, an algorithm ID or formula, source IDs, `evidence_status`, `basis_type`, `execution_status`, the missing-data behaviour and test IDs.
- **Basis types** keep religious and engineering claims apart:
  - VERIFIED_RELIGIOUS_RULE: a source states it.
  - CONTEMPORARY_APPLICATION: an institutional ruling on a modern case.
  - SCHOLARLY_INFERENCE: derived from a stated principle.
  - PROJECT_ACCOUNTING_ASSUMPTION: an engineering convention.
  - USER_CONFIRMED_INPUT: a fact only the user knows.
  - UNRESOLVED_DECISION: the evidence does not decide it; executed only as a bracket or after the user chooses.
- **School policies are composites by necessity.** The four schools have no classical text on fiat money, shares, funds, pensions or crypto. Each school policy therefore uses *named contemporary modules* for those decisions (IIFA 28/121/143, MWL 5/6, NZF, PS11). The `basis_type` field and the module ID make every such step visible. No school policy is labelled an authoritative implementation of the madhhab.
- **Institutions are modules, not policies.** IIFA, the Muslim World League (MWL) Fiqh Council, AAOIFI 35, Kuwait Zakat House and NZF each cover only parts of the question. They appear as modules or as evidence for single decisions (matrix §2).

---

## 3. Formal rule contracts

The machine-readable contract for every sub-rule is in `zakat_policies.json`. This section is the human-readable form, grouped by rule ID.

Two abbreviations are used throughout:
- **Execution status:** EX executable · EXC executable with user confirmation · EST estimate only · RER requires expert review · UNS unsupported.
- **Policy columns:** ps = ps_local_v1, Han = hanafi_v1, Mal = maliki_v1, Sha = shafii_v1, Hnb = hanbali_v1.

### N1 — Monetary nisab benchmark

| | ps | Han / Mal / Sha / Hnb |
|---|---|---|
| Position | gold 85 g (PS02, PS03) | No classical fiat rule (Part A N1); user selects gold_85 (PS02) or lower_of_two (MWL1; B2 p76) |
| Inputs | gold price per fine gram (d), FX(d) | + silver price (d) if lower_of_two |
| Formula | N = 85 × Pg | N = 85 × Pg, or min(85 × Pg, 595 × Ps) |
| Missing data | INCOMPLETE_ASSESSMENT (price) | REQUIRES_USER_CONFIRMATION (no choice); INCOMPLETE_ASSESSMENT (price) |
| History | N(d) per day; carry forward ≤ any age, warning after 31 days | same |
| Execution | EX | EXC |
| User text | "Nisab = 85 g of pure gold at the price of [date] ([source]): [amount]. Official Palestinian 1447/2026 threshold: JOD 7,000 (shown separately)." | "This school sets no rule for paper money. You chose [gold / lower of gold and silver] (source)." |

### N2 — Weights
85 g of gold and 595 g of silver in all five policies (D-N, Ibn Uthaymin 18/138; AA2 3/2/2; PS02). The NZF weights (87.48 g / 612.36 g) are an UNSUPPORTED module. B2 p21's 600 g figure is not used: B2 p76 and ZATCA give 595 g. **EX.**

### N3 — Purity
`FineGrams = GrossGrams × Karat / 24` in every policy (consensus stated by Ibn al-Mundhir and Ibn Hazm, D-P; AA2 5/1/2). The Hanafi and Maliki rules on circulating debased *coins* are UNSUPPORTED: they are classical coin rules, not modern jewellery rules. Missing karat → REQUIRES_USER_CONFIRMATION. **EX.**

### N4 — Combining

| | ps | Han / Mal / Hnb | Sha |
|---|---|---|---|
| Position | one value pool (MWL1; v0.7) | gold and silver combined (B2 p31; D-M) | never combined (al-Nawawi in B2 p31) |
| Algorithm | ALG-POOL-01 | ALG-POOL-02 (value, with parts check) | ALG-POOL-03 (separate pools; cash bracket) |
| Exceptions | — | value vs parts disagree → RER (G03b) | cash with metals unresolved → RER (G30) |
| Execution | EX | EXC | EX (metals) / RER (cash with metals) |

### H1 / H2 — Start and continuity of the hawl

| | ps, Mal, Sha, Hnb | Han |
|---|---|---|
| Position | nisab continuous all year; any dip resets (B1 p4; B2 p30–32; al-Nawawi, Majmu' 5/491 via IQ1) | opening and closing nisab; total loss resets (B2 p30–32) |
| Algorithm | ALG-HAWL-01 | ALG-HAWL-02 |
| Trade goods | Mal/Sha: end-of-year test (H6-010, RER when mixed with cash); Hnb continuous; ps continuous (strictest, disclosed) | endpoints |
| Debt in scan | ps: no (assumption); Sha: n/a; Mal/Hnb: bracket ALG-HAWL-03 | bracket |
| Missing data | an unknown day breaks continuity; a left-censored start → INSUFFICIENT_HISTORICAL_DATA (estimate) | same |
| History | backdated entries re-materialise balances; the result recomputes (G26/G27) | same |
| Execution | EX | EXC |

### H3 / H4 / H5 — Acquisitions, growth, advance payment

| | ps | Han | Mal | Sha | Hnb |
|---|---|---|---|---|---|
| Acquisitions (salary, gift, inheritance, bonus) | pooled date (v0.7 §5A) | join existing hawl (DH-K) | own hawl, counts for nisab (DH-M) | own hawl (DH-S) | own hawl (DH-B) |
| Growth (bank/trade profit, market value) | follows principal | follows | follows | follows | follows |
| Dividends, rent received | cash (pooled) | joins | lot (inference) | lot | lot |
| Advance payment | info portion only | permitted (not needed) | **not permitted** (MOJ) | ≤ 1 lunar year | permitted (2-year limit unverified) |
| Algorithm | ALG-LOT-00 | ALG-LOT-00 | ALG-LOT-01 | ALG-LOT-01 | ALG-LOT-01 |
| Output | `zakat_due` + `info_advance_portion` | `zakat_due` | `zakat_due` (matured) + not yet due | `zakat_due` + ADVANCE_PAYMENT_ESTIMATE | same as Sha |
| Execution | EX | EX | EXC (RER if FIFO ≠ LIFO) | same | same |

### H6 — Calendar and rate
Lunar year (D-H). Tabular civil calendar, epoch JDN 1948440 (ALG-CAL-01; project choice). Rate 2.5% (consensus stated by Ibn Rushd and Ibn Qudama, D-R; AA2). The solar 2.577% is an UNSUPPORTED module (AA2 3/2/4, footnote 2: 2.5775% in a leap year). Rounding is half-up to the minor unit, once (CALC-001). **EX.**

### J1–J3 — Jewellery and metals

| | ps | Han | Mal / Sha / Hnb |
|---|---|---|---|
| Customary, worn | excluded (PS13) + Hanafi caution note (v0.7 D5) | included (D-J; B2 p76–78) | excluded (Hnb note: one narration includes) |
| Beyond custom | user-quantified excess included | whole item included | bracket [excluded, whole item] → RER |
| Savings, trade, hoarded | included | included | included |
| Forbidden items | included (inference) | included | included (D-F, al-Nawawi 6/35; others inference) |
| Gemstones | excluded unless trade (D-G2, consensus stated by Ibn Abd al-Barr) | same | same |
| White gold | gold content (D-W; B2 p78) | same | same |
| Gold ETF / fund | user fraction; allocated physical may be confirmed as gold | same | same |

Inputs: gross weight, karat, purpose, and excess weight where relevant. Missing → REQUIRES_USER_CONFIRMATION (never 0).

### D1–D4 — Debts: see §5.

### R1 / R2 — Receivables and benefits

| | ps | Han | Mal | Sha | Hnb |
|---|---|---|---|---|---|
| Strong receivable | user fraction (v0.7 D4) | accrues yearly, payable on receipt (B2 p24–25, DR) | zakat for one year on collection (B2 p24–25, K7; RER) | accrues, payable on receipt | accrues, payable on receipt |
| Doubtful, recovered | UNDETERMINED (G16) | new hawl on receipt | one year (RER) | past years on receipt (RER) | disputed |
| End-of-service benefit | excluded until determined and payable (IIFA 143 VI(a), module) | same module | same | same | same |
| Unpaid wages, deferred dowry (as receivables) | not supported (v0.7) | weak debt (RER) | NOT_FOUND | NOT_FOUND | NOT_FOUND |

### S1 / S2, T1 / T2, P1, C1 — Modern instruments and assets
See ALG-ELIG-01. The key rules:
- Trading shares at market value (IIFA 28, PS11, NZF): EX for ps, EXC for schools.
- Income shares: ps uses 0% with dividends counted in cash (PS11). Schools must choose a module: PS11, NZF 25%, or IIFA 121 (unsupported, needs company data).
- Company-paid zakat: ps UNS, schools EXC (I28).
- Funds and ETFs: user fraction required; no default.
- Trade goods at market value on the assessment date. Rental property principal excluded, rent counted when received. Personal-use assets excluded.
- Locked pension excluded until received (I143, v0.7 D3).
- Coin crypto at market value with the PSCR note. Stablecoins, staking and locked tokens: UNS.

---

## 4. Nisab engine — answers per school

| Question | ps | Han | Mal | Sha | Hnb |
|---|---|---|---|---|---|
| 1. Assets in the same pool | all included monetary assets | all (gold + silver + money + trade) | all | money + trade only | all |
| 2. Separate pools | none | none | none | gold (weight), silver (weight), money | none |
| 3. Threshold for fiat | 85 g gold | user: gold_85 / lower_of_two | same | same | same |
| 4. Needs contemporary supplement | fiat (PS02 is itself contemporary) | fiat benchmark, shares, funds, crypto, pensions | same | same + cash pool assignment | same |
| 5. One metal reaches nisab, the other not | combined by value | value; parts check if metals only | same | metal below nisab not zakatable; whether cash rescues it is bracketed | value; parts check |
| 6. Incomplete price history | carry forward; > 31 days warn; none on or before d → INCOMPLETE | same; silver series needed for lower_of_two | same | same | same |

**Worked examples** (synthetic gold $100/g, silver $1/g):
- **G03:** gold 80 g + silver 550 g → value 8,550 ≥ 8,500, parts 1.865 → ps, Han, Mal, Hnb due 213.75. Sha: neither metal reaches its own nisab → BELOW.
- **G03b:** gold 10 g + silver 500 g with lower_of_two (N = 595) → value 1,500 ≥ 595 but parts 0.958 < 1 → Han, Mal, Hnb REQUIRES_EXPERT_REVIEW [0, 37.50]. ps BELOW (N = 8,500). Sha BELOW.
- **G04:** 100 g 18K + 20 g 21K = 75 + 17.5 = 92.5 g fine → 231.25 everywhere.

## 5. Debt engine

| Decision | ps | Han | Mal | Sha | Hnb |
|---|---|---|---|---|---|
| Qualifying debt (predicate) | user-confirmed **currently due**, unpaid, eligible amount | creditor has a human claimant; due or deferred; principal only | human debt; deferred dowry included (K2M); against monetary wealth; after offset by surplus non-zakatable assets | none | human debt «مطلقا» (B2 p26); principal only |
| Amount | Σ due × liability share | Σ outstanding principal × share (+ unpaid prior zakat) | max(0, Σ principal − surplus) or bracket | 0 | Σ outstanding principal × share (prior zakat bracketed) |
| Interest | never | never (AA2 6/2/4, applied) | never | — | never |
| Affects initial nisab (start) | no (assumption) | bracket | bracket | no | bracket |
| Affects continuity | no | n/a (endpoints) | bracket | no | bracket |
| Affects assessment nisab | yes: W vs N | yes | yes | no | yes |
| Affects zakat base | yes | yes | yes | no | yes |
| Multiple pools | single pool | single pool | money pool only | n/a | single pool |
| Missing repayment data | due amount blank → REQUIRES_USER_CONFIRMATION | interest unknown → REQUIRES_USER_CONFIRMATION | no surplus value → RER bracket | — | as Han |
| Allocation with lots | — | — | bracket: against matured first vs unmatured first | — | bracket |

Results for the same data:
- **G12** (cash 30,000; mortgage 100,000 outstanding, 500 due): ps 737.50 · Han BELOW · Mal [0, 750] · Sha 750 · Hnb BELOW.
- **G13** (credit card 2,000 due): ps 450 · Han 450 · Mal [450, 500] · Sha 500 · Hnb 450.
- **G14** (prior zakat 400): ps 500 (not modelled) · Han 490 · Mal [490, 500] · Sha 500 · Hnb [490, 500].

## 6. Statuses

The precedence and scope are in ALG-STATUS-01. Mapping from v0.7:

| v0.7 | This spec |
|---|---|
| PENDING_DATA | PENDING_FINANCIAL_SYNC |
| INCOMPLETE_DATA | INCOMPLETE_ASSESSMENT (missing price/FX, sync error) or REQUIRES_USER_CONFIRMATION (blank setting) |
| BELOW_NISAB | BELOW_NISAB |
| HAWL_NOT_COMPLETED | HAWL_NOT_COMPLETED |
| ESTIMATE_ONLY | INSUFFICIENT_HISTORICAL_DATA (with `hypothetical_amount`) |
| ESTIMATED_DUE | ESTIMATED_ZAKAT_DUE |
| — | REQUIRES_EXPERT_REVIEW, ADVANCE_PAYMENT_ESTIMATE, UNSUPPORTED_ASSET, UNSUPPORTED_POLICY (new) |

**Zero vs unknown.** 0 is returned only for BELOW_NISAB and HAWL_NOT_COMPLETED, after complete inputs. A missing price, classification, ownership, due amount or history gives null, with bounds when computable (G20, G23, G29b).

## 7. Worked example — G30 mixed portfolio

Inputs:
- Cash 6,000.
- Savings gold 40 g 24K (4,000).
- Trading shares 5,000.
- A car.
- Customary jewellery 50 g 21K (43.75 g fine = 4,375).
- Credit card 1,000 (all due).
- Mortgage 50,000 outstanding, 400 due.

Held all year from a known zero; N = 8,500.

| Step | ps | Han | Mal | Sha | Hnb |
|---|---|---|---|---|---|
| Included assets | 6,000 + 4,000 + 5,000 = 15,000 | + jewellery 4,375 = 19,375 | 15,000 | money 11,000; gold pool 40 g | 15,000 |
| Debt | 1,000 + 400 = 1,400 | 51,000 | 51,000 − surplus (unknown) | 0 | 51,000 |
| W | 13,600 | 0 | [0, 15,000] | 11,000 (+4,000 if cash joins gold) | 0 |
| Nisab test | ≥ 8,500 | < | bracket | money ≥ 8,500; gold 40 g < 85 g | < |
| Result | **DUE 340.00** | **BELOW** | **EXPERT [0, 375]** | **EXPERT [275, 375]** | **BELOW** |

## 8. Traceability

- Every decision → `source_ids` (63 sources in `zakat_policies.json`, including the research IDs and V07, BZ5710, D-R, D-G) → `test_case_ids`.
- Every golden scenario is referenced by at least one decision, and every referenced test exists (validated by script).
- Algorithms → `algorithm_id` → `ZAKAT_CALCULATION_ALGORITHMS.md`.
- Expected values → `reference_engine.py` (re-runnable).

**What the evidence does not support** is listed in `ZAKAT_POLICY_GAPS.md`. No consensus is asserted unless a cited source states it: D-R (rate), D-G (20 mithqal), D-P (alloys), D-G2 (gemstones), D-A (no advance before nisab).
