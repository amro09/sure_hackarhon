# Zakat calculation algorithms

**Version 1.0 — 4 December 2026.** Deterministic pseudocode for every algorithm ID referenced in `zakat_policies.json`. `reference_engine.py` implements these algorithms in Python (Decimal arithmetic) and produced `ZAKAT_GOLDEN_TEST_CASES.json`. The Ruby implementation must reproduce those results.

Conventions:
- All money is BigDecimal. No floats anywhere.
- Rounding happens only once, on the final amount: half-up to the currency's minor unit (CALC-001, project assumption).
- `d` is a Gregorian `Date` in the family's time zone. `today` is computed in that time zone.
- `A(d)` is the value of included assets, `D(d)` the deductible debt, `W(d) = max(0, A(d) − D(d))`, and `N(d)` the nisab.
- "Pool" is a set of assets tested together against one threshold (N4).

---

## ALG-CAL-01 — Tabular Islamic calendar and anniversary

The religious rule is a lunar year (H6, source D-H). The tabular civil calendar is the project's chosen implementation (v0.7 §6); it is not moon sighting.

```text
EPOCH = 1948440                       # JDN of 1 Muharram 1 AH (civil)
leap(y)        = ((14 + 11*y) mod 30) < 11
month_len(y,m) = 30 if m odd; 29 if m even and m != 12; for m == 12: 30 if leap(y) else 29
h_to_jdn(y,m,d) = d + ceil(29.5*(m-1)) + 354*(y-1) + floor((3 + 11*y)/30) + EPOCH - 1
jdn_to_h(j):
    y = floor((30*(j - EPOCH) + 10646) / 10631)
    m = min(12, ceil((j - (29 + h_to_jdn(y,1,1))) / 29.5) + 1)
    d = j - h_to_jdn(y,m,1) + 1
anniversary(date, n=1):
    (y,m,d) = jdn_to_h(gregorian_to_jdn(date))
    y = y + n
    d = min(d, month_len(y,m))         # clamp 30 -> 29
    return jdn_to_gregorian(h_to_jdn(y,m,d))
```

The lunar year is 354 or 355 days. Required tests:
- 2025-01-01 is 1 Rajab 1446; its anniversary is 2025-12-21 (G01).
- Round-trip every day from 1400 to 1500 AH.
- The day-30 clamp.
- The year-end leap transition.

---

## ALG-NIS-01 — Nisab on a date

```text
price(metal, d) = latest observation with date <= d        # never a future quote
if price is missing                       -> nisab(d) = MISSING  -> INCOMPLETE_ASSESSMENT
if (d - price_date) > 31 days             -> warning STALE_PRICE (still calculate)
G(d) = 85  × gold_price_per_fine_gram(d)      # N2-001
S(d) = 595 × silver_price_per_fine_gram(d)
nisab(d) =
    gold_85       : G(d)                                          # PS02 (ps_local_v1)
    lower_of_two  : min(G(d), S(d))                               # MWL1; B2 p76
    unset         : -> REQUIRES_USER_CONFIRMATION                 # school policies, N1-010
```

Equality qualifies (`A >= N`). The nisab is never deducted from the base.

Limits:
- The NZF conventions (87.48 g and 612.36 g) are a separate module and are UNSUPPORTED.
- 85 g × the price of 24K gold assumes the price is per *fine* gram. A price quoted per gram of 21K must first be divided by 21/24.

---

## ALG-POOL-01 — Value aggregation, single pool (ps_local_v1)

```text
for each included asset x on date d:
    value(x,d) = native_value(x,d) × fx(x.currency → base, d) × ownership(x) × eligible_fraction(x)
    gold/silver: native_value = gross_g × karat/24 (or × purity) × price_per_fine_gram(d)
A_money(d) = Σ value(x,d)
```

## ALG-POOL-02 — Value aggregation with parts check (hanafi_v1, maliki_v1, hanbali_v1)

These schools combine gold and silver (B2 p31). The combining method is not settled in the sources: by value, or by parts.

```text
A(d) as in ALG-POOL-01
if the pool contains only physical gold and silver (no other monetary assets):
    parts = fine_gold_g / 85 + fine_silver_g / 595
    value_ok = A(d) >= nisab(d)
    parts_ok = parts >= 1
    if value_ok != parts_ok:
        result = range[BELOW_NISAB (0), ESTIMATED_ZAKAT_DUE (2.5% × A)] with REQUIRES_EXPERT_REVIEW:N4_value_vs_parts
```

When cash or other assets are present, the parts formula is undefined because fiat has no weight. The engine then uses value only and labels the step SCHOLARLY_INFERENCE (G03b shows the disagreement case).

## ALG-POOL-03 — Separate metal pools (shafii_v1)

Al-Nawawi, quoted in B2 p31: «لا يضم الذهب إلى الفضة… بلا خلاف» (gold is never combined with silver).

```text
gold pool   : obligation iff fine_gold_g   >= 85     (weight test; value used only for the amount)
silver pool : obligation iff fine_silver_g >= 595
money pool  : cash + trading shares + crypto + trade goods + included fractions; test A_money(d) >= nisab(d)
UNRESOLVED (N4-021): does fiat money join the gold or the silver pool?
    lower scenario: three separate pools
    upper scenario: the money pool absorbs the gold pool (by value); silver stays separate
    if the results differ -> REQUIRES_EXPERT_REVIEW:N4_shafii_cash_with_metals (G30)
Run the bracket only if the user holds both metals and non-metal money.
```

---

## ALG-HAWL-01 — Continuous nisab (ps_local_v1, maliki_v1, shafii_v1, hanbali_v1)

```text
start = null; prev = UNKNOWN; censored = false
for d in coverage_start .. as_of:
    if any input missing on d: start = null; prev = UNKNOWN; continue
    if not pool_ok(d):       start = null; prev = BELOW;   continue    # any dip resets (B1 p4; B2 p30–32; IQ1)
    if start == null:
        start = d
        censored = (prev != BELOW)                 # left-censored: no known below-nisab day before
    prev = ABOVE
    if d == anniversary(start, n) for some n >= 1: record assessment(d, start, censored)
pool_ok(d) = A_pool(d) − D_hawl(d) >= nisab(d)     # D_hawl(d) = 0 unless ALG-HAWL-03 lower scenario
```

- A completed anniversary keeps the same `start`; the next year begins immediately.
- Trade goods under maliki_v1 and shafii_v1 are tested only at year end (H6-010). When they sit in a pool with cash, the continuous scan above is the strict variant. The engine must also run an end-only variant for the trade part; if the two disagree, the result is REQUIRES_EXPERT_REVIEW. Not exercised by the golden set (no scenario mixes trade goods with dipping cash): gap GAP-09.

## ALG-HAWL-02 — Endpoints with total-depletion reset (hanafi_v1)

```text
start = null; prev = UNKNOWN
for d in coverage_start .. as_of:
    if any input missing on d: start = null; prev = UNKNOWN; continue
    if A_pool(d) <= 0:   start = null; prev = BELOW; continue     # total loss resets (B2 p30–32)
    if start == null:
        if not pool_ok(d): prev = BELOW; continue                 # opening nisab required
        start = d; censored = (prev != BELOW)
    prev = ABOVE
    if d == anniversary(start):
        if pool_ok(d): record assessment(d, start, censored)      # closing nisab required
        else: record BELOW_NISAB(d); start = null; prev = BELOW   # SCHOLARLY_INFERENCE: next cycle starts at the next nisab day
```

Two interpretation choices are recorded in the policy note:
- "Total depletion" means the pool's *known* value reached 0.
- A below-nisab closing value ends the cycle.

Unknown days inside the year cannot rule out depletion, so they break the cycle, exactly as in ALG-HAWL-01.

## ALG-HAWL-03 — Debt inside the hawl scan (bracket)

```text
policies: hanafi_v1, maliki_v1, hanbali_v1   (ps_local_v1: debts excluded from the scan, v0.7 §5; shafii_v1: no debt)
lower scenario: D_hawl(d) = deductible debt on d per the policy's debt algorithm (historical balances of liabilities)
upper scenario: D_hawl(d) = 0
```

If the two scenarios give different statuses or amounts, the result is REQUIRES_EXPERT_REVIEW:H2_debt_in_hawl. Whether debt prevents the *start* of the hawl, as well as the obligation at year end, is not established in the evidence.

---

## ALG-LOT-00 — Pooled single date (ps_local_v1, hanafi_v1)

```text
Zakat(a) = 0.025 × W(a)  for the pool anniversary a
ps_local_v1 also reports info_advance_portion = 0.025 × value of money younger than one lunar year (ALG-LOT-01 split),
    labelled: "Hanafi: obligation. Shafi'i/Hanbali: permitted advance. Maliki: advance not permitted."
```

## ALG-LOT-01 — Own hawl per acquisition, counting for nisab (maliki_v1, shafii_v1, hanbali_v1)

The religious rule (DH-M, DH-S, DH-B; B2 p31 Q25): acquired wealth has its own hawl but counts toward nisab. The *consumption order* is not religious. It is a project accounting assumption (LOT-001) and is bracketed.

```text
lots = inflow events into the money pool, excluding:
       internal transfers (Transaction.kind in funds_movement, cc_payment, loan_payment, investment_contribution),
       currency exchanges and conversions between zakatable forms (B2 p81 Q11, p87 Q8: they continue the same hawl)
growth (bank profit, trade profit, market value) is not a lot: it follows its principal (H4-001)
dividends and rent received are lots (H4-002, SCHOLARLY_INFERENCE, review)
outflow: consume lots
    lower scenario: FIFO (oldest first) -> less matured money remains
    upper scenario: LIFO (newest first) -> more matured money remains
lot.hawl_start = max(lot.acquired_on, pool.start)         # pool continuity resets every lot
at the pool anniversary a:
    matured   = Σ remaining(lot) where anniversary(lot.hawl_start) <= a
    unmatured = Σ remaining(lot) otherwise
    non-lot pool assets (gold, shares, trade goods) are a legacy lot starting at pool.start
debt allocation (unresolved, bracketed): lower = against matured first; upper = against unmatured first
due_now   = 0.025 × matured_net
advance   = 0.025 × unmatured_net
    shafii_v1, hanbali_v1 : ADVANCE_PAYMENT_ESTIMATE (permitted; Shafi'i up to 1 lunar year, B2 p17)
    maliki_v1             : NOT YET DUE, not payable in advance (MOJ)
if the lower and upper due_now differ -> REQUIRES_EXPERT_REVIEW:LOT_consumption_convention (G07)
```

Each later lot becomes due on its own anniversary. MVP assesses at the pool anniversary only; per-lot due dates are P1 (GAP-07).

---

## ALG-DEBT-00 — No deduction (shafii_v1)

`D = 0` (B2 p25, quoting مغني المحتاج 2/125).

## ALG-DEBT-01 — Currently due, confirmed (ps_local_v1)

```text
for each liability L with zakat setting:
    if due_amount is blank: -> REQUIRES_USER_CONFIRMATION (never 0)
    D += due_amount(L) × liability_share(L) × fx
interest, future principal, full outstanding balances: never deducted (D2-001, D2-002)
applied only at assessment (H2-002)
```

## ALG-DEBT-02 — Human-claim outstanding principal (hanafi_v1, hanbali_v1)

```text
for each liability L:
    if creditor_type(L) != human:                 skip      # Hanafi: debts without a human claimant do not count (B2 p26)
    principal(d) = outstanding_balance(L, d) − interest_component(L, d)   # interest never deducted (AA2 6/2/4)
    if interest_component unknown:                -> REQUIRES_USER_CONFIRMATION
    D(d) += principal(d) × liability_share(L)
hanafi_v1 only: + unpaid prior zakat confirmed by the user (D4-010)
hanbali_v1: unpaid prior zakat bracketed [deducted, not deducted] (D4-040, DISPUTED)
```

The Hanafi B2 p26 text covers deferred debts and deferred dowry, so the full outstanding principal is used. For Hanbali, B2 p26 says «مطلقا» ("outright"), but the deferred-debt variant was not reopened in the original books, so it is EXECUTABLE_WITH_CONFIRMATION with a note.

## ALG-DEBT-03 — Maliki: debt against monetary wealth after surplus offset

```text
debt = Σ human outstanding principal × share
if user provided surplus_non_zakatable_assets_value S:
    D = max(0, debt − S)                     # surplus offsets first (K2M; hierarchy unverified)
else:
    bracket D ∈ [debt, 0] -> REQUIRES_EXPERT_REVIEW:D1_maliki_surplus_offset
D reduces the money pool only (not livestock/crops; not in scope)
```

---

## ALG-ELIG-01 — Asset eligibility (per asset, per policy)

`EligibleValue = ValuationBasis × OwnershipFraction × EligibleFraction` is sufficient **only** for the rows marked "formula" below. The other rows need their own algorithm or are unsupported.

| Category (Sure source) | Valuation basis | Eligible fraction | Hawl | Status |
|---|---|---|---|---|
| Cash, bank deposit (Depository) | balance on d | 1 | pool | formula |
| Gold/silver held as savings or coins | gross_g × karat/24 × price(d) | 1 | pool | formula; needs weight + karat input |
| Customary jewellery | same | ps, Mal, Sha, Hnb: 0 · Han: 1 | pool | formula |
| Jewellery beyond custom | same | ps: excess_g/gross_g (user) · Han: 1 · others: bracket [0, 1] | pool | ALG-BRACKET-01 |
| Gemstones (no gold/silver) | — | 0 unless trade (D-G2 consensus) | — | formula |
| White gold | gold content only | 1 | pool | needs karat |
| Gold ETF / fund | market value | user fraction; allocated physical gold may be confirmed as gold | pool | REQUIRES_USER_CONFIRMATION |
| Trade inventory, property for resale | market value at assessment | 1 | pool (growth follows) | formula |
| Personal use (home, car, OtherAsset personal) | — | 0 | — | formula |
| Rental property | — | 0 (principal) | rent counted in cash when received | formula + lots |
| Trading shares (Investment) | market value of holdings | 1 | pool | formula |
| Income shares | market value | ps: 0 (dividends in cash) · schools: module PS11 0 / NZF25 0.25 / IIFA121 unsupported | — | module choice required |
| Shares where the company pays zakat | — | ps: UNSUPPORTED · schools: 0 if the user confirms (I28) | — | confirmation |
| Mutual funds, ETFs, REITs, sukuk | market value | user fraction; none -> REQUIRES_USER_CONFIRMATION | pool | no verified universal rule |
| Conventional bonds | principal only; interest excluded | user fraction | pool | interest separation needs input |
| Pension, locked | — | 0 if the user confirms not withdrawable (I143; v0.7 D3); zakatable after receipt | — | confirmation |
| Pension, withdrawable or controlled | market value | user fraction (NZF proxies offered) | pool | confirmation |
| Strong receivable | face value | ps: user fraction · Han/Sha/Hnb: accrues, payable on receipt (reported as `deferred_due_on_receipt`) · Mal: on collection | — | ALG-ELIG-01 + report |
| Doubtful receivable | — | not now; on recovery: per-school rules unresolved | — | UNDETERMINED (G16) |
| Coin crypto | market value | 1 + PSCR permissibility note | pool | confirmation |
| Stablecoins, staking rewards, locked tokens | — | UNSUPPORTED -> bounds [0, value], INCOMPLETE_ASSESSMENT | — | unsupported |
| Shared or joint accounts | — | ownership fraction confirmed by the user; access ≠ ownership | — | confirmation |

---

## ALG-BRACKET-01 — Lower/upper evaluation of unresolved decisions

```text
Each uncertainty source u has kind ∈ {USER_CONFIRMATION, EXPERT_REVIEW, UNSUPPORTED_ASSET}.
Every uncertainty is monotone:
    including an asset can only raise zakat; deducting a debt can only lower it;
    a higher A(d) series can only make continuity easier; FIFO gives less matured money than LIFO.
Therefore two runs suffice:
    lower = every uncertain asset excluded, every uncertain debt deducted, FIFO, debt in hawl,
            metal pools kept separate
    upper = the opposite choices
if lower == upper (status, due, advance): return the definite result and list the unresolved inputs as "without effect"
else: status = INCOMPLETE_ASSESSMENT          if any UNSUPPORTED_ASSET
               REQUIRES_USER_CONFIRMATION     if only user-resolvable inputs
               REQUIRES_EXPERT_REVIEW         otherwise (including accounting conventions)
      zakat_due = null; zakat_due_range = [lower.due, upper.due]; status_range = [lower.status, upper.status]
```

The range is never shown as a payable amount.

## ALG-STATUS-01 — Status precedence (assessment level; first match wins)

| # | Status | Condition | Amount |
|---|---|---|---|
| 1 | PENDING_FINANCIAL_SYNC | any included account `syncing?` | null |
| 2 | UNSUPPORTED_POLICY | policy not selectable or display = educational_reference | null |
| 3 | INCOMPLETE_ASSESSMENT | missing price/FX on the assessment date, sync error, or an unsupported asset with an effect | null (bounds if any) |
| 4 | REQUIRES_USER_CONFIRMATION | blank classification, ownership, due amount, benchmark (schools) or module, with an effect | null (bounds) |
| 5 | REQUIRES_EXPERT_REVIEW | unresolved fiqh or accounting decision with an effect | null (bounds) |
| 6 | INSUFFICIENT_HISTORICAL_DATA | anniversary reached, start left-censored, no valid override | null; `hypothetical_amount` |
| 7 | BELOW_NISAB | W(as_of or anniversary) < N under every scenario | 0 |
| 8 | HAWL_NOT_COMPLETED | W >= N, no anniversary since start | 0; projection |
| 9 | ESTIMATED_ZAKAT_DUE | completed hawl, W >= N | 2.5% × base |
| — | ADVANCE_PAYMENT_ESTIMATE | component status beside 9 (Shafi'i/Hanbali unmatured lots) | separate field |
| — | UNSUPPORTED_ASSET | asset-level status; feeds 3 | — |

Scope of each status:
- Asset level: UNSUPPORTED_ASSET, REQUIRES_USER_CONFIRMATION.
- Pool level: BELOW_NISAB, HAWL_NOT_COMPLETED, ESTIMATED_ZAKAT_DUE, INSUFFICIENT_HISTORICAL_DATA.
- Assessment level: all of them.

Statuses 1–6 prevent a definitive amount. Statuses 3–5 permit bounds. Statuses 9 and the ADVANCE component may coexist, and warnings (STALE_PRICE, notes) coexist with any status.

---

## ALG-ORDER — Order of operations per policy

```text
0  as_of / assessment dates  (anniversaries are outputs of step 9, so steps 1–8 run over the whole coverage window)
1  sync state          -> PENDING_FINANCIAL_SYNC stops here
2  authorization       Account.accessible_by(user) ∩ Current.family
3  ownership           user-confirmed fraction (access is not ownership)
4  classification      category/purpose per account; per-policy eligibility (ALG-ELIG-01)
5  valuation           dated balances, holdings, karat × weight × price
6  currency            dated FX into the profile currency
7  pools               ps/Han/Mal/Hnb: one money pool · Sha: gold / silver / money (+ bracket)
8  nisab series        ALG-NIS-01 for every day in coverage
9  hawl                ALG-HAWL-01 or -02 on A(d) [− D(d) in the ALG-HAWL-03 lower scenario] -> anniversaries
10 debts               at each anniversary: ALG-DEBT-0x  (ps: never in step 9)
11 assessment nisab    W(a) >= N(a)   (Shafi'i gold/silver pools: weight test)
12 lots                ALG-LOT-01 split (Mal/Sha/Hnb); ALG-LOT-00 (ps/Han)
13 zakat               0.025 × due base; advance or not-yet-due separately
14 rounding            final amounts only
15 bracket and status  ALG-BRACKET-01, ALG-STATUS-01
16 explanation         every line: value, fraction, FX date, price date and source, rule IDs, source IDs
```

Why the order matters:
- Debt before nisab changes the obligation (G12: Hanafi BELOW, Shafi'i DUE).
- Debt inside the hawl changes the start date (ALG-HAWL-03).
- Lots must be computed after the hawl start, because `lot.hawl_start = max(acquired_on, pool.start)`.

**Circular dependencies and how they are resolved.**
- *Pools ↔ nisab under Shafi'i*: resolved by fixing pools first (step 7) and bracketing the fiat pool.
- *Lots ↔ hawl*: pool continuity is evaluated on the pool total (all lots count toward nisab), then lots are split. A lot never affects whether the pool reaches nisab.
- *Debt allocation ↔ lots*: debt is applied at pool level first, and its split between matured and unmatured money is bracketed.
- *Anniversary ↔ assessment date*: the scan runs over the whole coverage window, and assessments are read off it.
