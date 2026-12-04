# Zakat in Sure — Master Reference v0.7 (final)
**The Unemployed | Foothill Sidequest | 4 December 2026 | Final implementation reference — research verified (supplied files + original web pages); policy not a fatwa; not yet implemented**

## 1. Executive decision and scope
Build an individual, record-driven Zakat assessment inside Sure. Automatically discover authorized accounts, reconstruct daily eligible wealth, detect candidate Hawl anniversaries, and recompute historical estimates after native synchronization. Ask only for information the ledger cannot establish: beneficial ownership, asset purpose, external wealth, debt eligibility and uncertain history. This is a proposed policy, not a certified fatwa or an implemented feature. Adult personal Zakat al-Mal only; agriculture, livestock, Fitr, corporate obligations and payment initiation are outside scope, not exempt.

## 2. Evidence and policy governance
Palestinian Higher Fatwa Council and Dar Al-Ifta are primary; IIFA and NZF supply explicitly labeled extensions. V = relevant passage retrieved (see section 19 for newly checked sources); P = prior review only; E = engineering choice; C = conditional proposal; U = unresolved. The original eight summaries are secondary evidence. Both supplied books (B1, B2) were read for every Zakat al-mal chapter in v0.5/v0.6; see 2A for method and 2B for the status of every claim. Repository findings in section 9 are team-verified at the supplied commit, not independently rerun in this revision. No scholarly certification or runtime validation is claimed.

## 2A. Verification method and status (v0.6)

Every religious or numeric claim used by the policy was checked against one of two kinds of evidence:

- **S** = verified in a file the team supplied, at the cited page.
- **W** = verified on the original web page on 4 December 2026. The page was re-opened in this revision; the URL is given in section 17 or 19.

A claim with neither tag is an engineering choice (E), and is labelled as such.

| ID | Supplied file | How it was read | Page convention |
|---|---|---|---|
| B1 | الأصول في مسائل الفقه – كتاب الزكاة، عبد الله بن محمد الجهني (65 pp) | The PDF has no text layer, so all 65 pages were OCR'd (Arabic). Zakat al-mal pages 2–17 and 55–65 were read in full; pages 18–54 (crops, livestock, Fitr, recipients) are out of scope. Every number cited was checked against the page image. | PDF page = printed page |
| B2 | شرح كتاب الزكاة، قسم التوجيه الديني في لجنة الحج العليا السورية، إشراف عماد الجليلاتي، 1444هـ/2023م (147 pp) | Read in full: printed pp 13–42, 72–95 and 137–143; recipient chapters skimmed. | printed page = PDF page − 3 |
| R1–R8 | 01–08 research summaries | Read in full. Secondary; no contradiction with B1/B2 found except R2's silver figure (see below). | — |
| R9 | Source register | Read in full; 40 links extracted. | — |

### 2B. Status of every policy claim

| Claim | Status | Evidence |
|---|---|---|
| Monetary nisab = value of 85 g gold (not silver) | **W** | PS02 Fatwa 886 (Mufti Muhammad Ahmad Hussein), citing Council 1/225 of 20 Feb 2025 (JOD 5,600 for 2025) |
| Official 1447/2026 nisab = JOD 7,000 (24K at ≈ JOD 83/g × 85 g = 7,055, rounded) | **W** | PS03, published 23 Feb 2026 |
| 85 g = 20 mithqal of pure (24K) gold; zakat on pure content; fine grams = grams × karat ÷ 24 | **S** | B1 p8 (21K 97.14 g, 18K 113.33 g, 16K 127.5 g); B2 p21 Q3–Q4 |
| Silver nisab 595 g (information only) | **S + W** | B1 p9–10; B2 p76; ZATCA Zakat Individual guide §3.2. B2 p21 says 600 g (internal inconsistency); R2 says 595 g. |
| Lower-of-two (silver) practice is **not** used | **S + W** | Recorded by B2 p76, B1 p9 and ZATCA §3.1.1, and rejected locally by PS02 |
| Rate 2.5%; lunar year | **S** | B1 p6, p7, p10; B2 p21 |
| Solar-year alternative 2.577% (documented only) | **W** | NZF solar-year page (citing AAOIFI; NZF itself recommends lunar) |
| Hawl assessed at year-end value | **W** | PS05 Fatwa 891 |
| Continuous hawl: a dip below nisab resets it; complete loss resets under all schools | **S** (majority view; no local ruling found) | B1 p4; B2 p30 Q23, p31–32 Q26 |
| Pooled cash (one hawl date for all money) | **S + W** (Hanafi view; advance payment under the majority view) | B2 p31 Q25; B1 p6, p56; B2 p17 Q3; Ibn Baz fatwas (binbaz.org.sa 5710, 5789) |
| Same-owner transfers and currency exchange keep the hawl; cash → trade goods/trading shares keeps the hawl | **S + W** | B2 p81 Q11, p87 Q8; B1 p6, p17; PS11 (shares follow the existing hawl) |
| Debts: only currently due debts reduce the base; non-due obligations do not prevent zakat | **W + S** | PS05 (Council 2/95, 23 Feb 2012); B1 p63 |
| Personal home, car, furniture excluded | **W + S** | PS13 vol 6 p66–67; B1 p2, p16; B2 p21 Q5 |
| Customary jewellery excluded; savings or trade gold included | **W + S** | PS13 p65 ("what custom usually keeps" → no zakat; beyond that → zakat); B1 p13; B2 p77 |
| Land or property held for sale/trade: market value at each year-end | **W + S** | PS06 Fatwa 887 (Council 2/163, 10 May 2018); PS13 p66; B1 p16; B2 p88–89 |
| Rental property: no zakat on the asset; zakat on retained rent | **W + S** | PS13 p66–67; IIFA 2 (2/2); B2 p95 |
| Business: fixed assets excluded; inventory at market value after debts | **W** | PS13 p67 |
| **Trading shares: market value** | **W + S** | PS11 Council 1/133; IIFA 28; B2 p92 |
| **Income-held shares: zakat on the dividends only, not on the share value** (fixed-asset companies) | **W + S** | PS11 adopts this as the stronger view; IIFA 28 (Third); B2 p92; B1 p16. The IIFA 121 underlying-assets method and the NZF 25% proxy are documented alternatives. |
| Receivables: solvent debtor → every year; insolvent → one year after receipt | **W + S** | IIFA 1 (1/2); B1 p61; B2 p24–25 |
| Interest is not zakatable and must be disposed of; disposal is not zakat | **S + W** | B2 p27, p78–79; IIFA 143 (quoted via islamqa 361869: zakat on principal only) |
| Coin-type crypto and crypto held for resale: zakatable at market value | **W** (international) | NZF, approved 13 Aug 2023 |
| **Palestinian Higher Fatwa Council (2017): dealing in virtual currency (Bitcoin) prohibited "as long as its reality is as described"; buying and selling not permitted** | **W** (verbatim quotation by an official iftaa' body) | Text quoted verbatim by Jordan's General Iftaa' Department (aliftaa.jo Research 231) and by Ramallah News; reported by al-Iqtisadi, al-Hayat al-Jadida and bnews.ps (Mufti Muhammad Hussein). The Dar al-Ifta page itself was not located. |
| Pensions: NZF → defined-benefit 0%, defined-contribution on zakatable assets via proxies | **W** | NZF pensions page (Mufti Amjad, 8 Aug 2023) |
| Pension that cannot be withdrawn: no zakat (local practice view) | **S** | B1 p62 |
| End-of-service benefit: no zakat before receipt; hawl starts on receipt | **W** (Egyptian Dar al-Ifta, comparative) | dar-alifta.org fatwa 24319 |

## 3. Adopted policy
Implement exactly one policy: `ps_local_v1`. Use 85 g fine gold as monetary Nisab (PS02), 2.5% per lunar year, continuous Hawl, confirmed currently due eligible debts (PS05), market-value trading shares, income shares at 0% of share value with dividends counted in cash (PS11, D6), and customary jewellery exclusion (PS13). Continuous Hawl and pooled cash have no Palestinian ruling (19.8) but are supported by the majority view in the supplied books (B1 p4, p6, p56; B2 p30–32, p31 Q25) and, for pooled salary, by Ibn Baz's fatwas (5A). Supplementary crypto treatment and user-chosen asset fractions are labeled separately, not additional policy profiles.

Documented alternatives, not implemented: Hanafi-style opening/closing Nisab with reset upon complete loss; Gregorian annual assessment at 2.577% (NZF attribution to AAOIFI; original standard not obtained). No policy switcher or solar calculator in MVP.

## 4. Nisab and valuation
N(d) = 85 × fine gold price per gram in assessment currency on date d. Equality qualifies; Nisab is not deducted. For each date use the latest gold price on or before that date (carry forward). Display the actual price date and source on every result. If older than 31 days, show a stale-price warning but still calculate. If no observation exists on or before d, mark missing. Never use a future quote. Stale prices can affect Hawl crossing dates; disclose this limitation. Use dated FX, never silently substitute 1 for missing rates. P1: fetch XAU history through Sure's provider after checking direction, units and availability; 31.1034768 grams per troy ounce. XAU/XAG registry entries alone do not prove historical rates exist. Silver is an asset, not an alternative implemented Nisab. Hypothetical test price $100/g gives $8,500 and $212.50 at equality.

Also display the **official threshold** for the current Hijri year from the Palestinian Higher Fatwa Council (1447/2026: JOD 7,000, PS03) beside the live estimate (85 g × dated price), clearly labelled as two different things; the calculation always uses the dated price. Karat reference (rounded; S: B1 p8, B2 p21): 85 g fine = 97.14 g of 21K = 113.33 g of 18K = 127.5 g of 16K; the code computes grams × karat ÷ 24 exactly (T67).

## 5. Automatic Hawl detection

- Use daily account-level closing balances, authorized ownership shares, dated FX and historical Nisab.
- Hawl detection uses **eligible assets only**. Deduct debts at assessment, never during the historical threshold scan. This is an engineering/policy assumption requiring scholarly review.
- Sure materializes daily rows from the first record. Earlier dates are unknown, not zero. Show the coverage start. Unexpected missing rows inside coverage indicate integrity or sync problems.
- Start at the earliest date with complete eligible-account coverage. Excluded and zero-owned accounts do not constrain coverage. Account creation is not proof of acquisition.
- A known below-Nisab day resets the cycle. Unknown data breaks evidence of continuity; do not bridge it silently.
- Pool cash acquisitions into the existing Hawl: the Hanafi view, and a permitted advance payment under the majority view (B2 p31 Q25; B1 p6, p56; Ibn Baz). Council 1/133 joins shares to the existing hawl. See 5A. Separate lots are future work.

```text
start = null
history_starts_above_nisab = false
for d in chronological_dates:
  if required historical inputs missing:
    start = null; previous = unknown; continue
  if A(d) < N(d):
    start = null; previous = below; continue
  if start is null:
    start = d
    history_starts_above_nisab = (previous != below)
  previous = above
  if d == anniversary(start):
    record candidate anniversary and provenance
    # retain start until a known dip; compute later anniversaries from it
```

Initialize `previous = unknown`. A completed anniversary remains completed until a reset; do not reset the start merely because an anniversary passed. Do not infer payment or arrears. A gap before the current uninterrupted segment does not invalidate a later observed crossing. A gap within the claimed segment prevents confirmation unless the user explicitly attests the missing history.

Only two provenance flags: `history_starts_above_nisab` and `user_override`. The first means the start is left-censored (including a new segment after unknown data). Without an override, a completed candidate with this flag is estimate-only. A manual start date and reason may attest earlier history, but cannot cure missing current inputs or contradict an observed below-Nisab day after that start. Reject such an override and explain the reset. Use the override only for dates on or after its start. Daily closes cannot establish intraday continuity or external wealth.

**Example:** Assets rise from $8,000 to $10,000 at a known crossing with Nisab $8,500. After a lunar anniversary, assets remain $10,000 and confirmed due debt is $500. Hawl is complete based on assets; assessment base is $9,500 and estimate is $237.50. A historical $8,000 asset balance resets Hawl, regardless of today's debt.

### 5A. Source basis for the Hawl rules (new in v0.5)

- **Continuous hawl is the majority view, not only a project choice.** B1 p4: if the wealth falls below nisab during the year, no zakat is due at its end; a new hawl starts from the day nisab is complete again, *provided the drop was not a trick to escape zakat*. B2 p30 Q23 and p31–32 Q26 attribute this to the Maliki, Shafi'i and Hanbali schools for money. The Hanafi school checks only the two ends of the year, and **all** schools reset on complete loss. Policy text: "continuous hawl follows the majority view (B1 p4; B2 p30–32); the Hanafi endpoint view is documented, not implemented."
- **Exception for trade goods and shares held for trade.** Maliki and Shafi'i check nisab only at the end of the year; Hanbali checks the whole year; Hanafi checks both ends (B2 p32 Q26, p87 Q9). Continuous detection on the *aggregate* (cash + trade assets) is therefore the strictest view for trade assets. It is disclosed, not changed.
- **Exchanging zakatable wealth.** Money → another currency, or money → trade goods or trading shares, continues the same hawl (B2 p81 Q11; B2 p87 Q8; B1 p6, p17). Money → a personal-use asset (car, home) removes that money from the zakatable pool (B1 p6, p17; B2 p32 Q28). The aggregate series A(d) reproduces this automatically, because all eligible accounts are summed in one base currency and personal-use accounts contribute zero.
- **Pooled cash: sources.** Three positions are recorded:
  1. **Hanafi:** wealth acquired during the year (gift, inheritance, salary) joins the existing hawl (B2 p31 Q25).
  2. **Maliki, Shafi'i, Hanbali:** such wealth starts its own hawl but **does** count toward nisab (B1 p6; B2 p31 Q25).
  3. **Practical method** under the majority view: choose one fixed date and pay on everything held then. Ibn Baz, B1's shaykh and the Permanent Committee prefer it as "أيسر" for salaries (B1 p6; also Ibn Baz, binbaz.org.sa fatwas 5710 and 5789, W). Paying for money that has not completed its own year is **advance payment (تعجيل)**, which is permitted once nisab is owned (B1 p56; B2 p17 Q3). B2 p37 Q6 gives a worked example of both methods.

  **Policy text:** "MVP uses one hawl date for all cash. Under the Hanafi view this is the obligation itself; under the majority view, the part attributable to money received less than a lunar year before the anniversary is a permitted advance payment. The explanation panel states this."
- **Profit and growth follow the principal.** Trade profit and Islamic-bank profit join the principal's hawl (B1 p5; B2 p29 Q21; B2 p79 Q5). Interest is not zakatable wealth (B2 p79 Q5).
- **Anti-evasion.** Maliki and Hanbali: reducing or exchanging wealth shortly before the anniversary to escape zakat does not cancel it. Hanafi and Shafi'i: it does, but the act is disliked (B2 p16 Q1; B2 p88 Q10). **Engineering consequence:** the app cannot know intent. It applies the observed balances and shows a neutral note when a large outflow happens in the last 30 days before an anniversary. It never infers evasion.

### 5B. Assessment dates: what the page calculates (E, required for implementation)

Zakat becomes due on the **hawl anniversary** and is valued on that day (PS05: value at year-end, not at the start). The app therefore computes **anniversaries**, not "zakat for today".

- `anniversary(start, n)` = the n-th lunar anniversary of `start` (n = 1, 2, 3, …) using `Zakat::Calendar`. The detector records every anniversary reached **without a reset**. After an anniversary, the same start is kept (the next year begins immediately); only a known below-nisab day (or complete loss) resets it.
- For each anniversary `a`, the result is evaluated **on date a**: A(a), D(a), W(a), N(a), status (section 8 precedence), amount = W(a) × 2.5% when due.
- The page shows three blocks:
  1. **Last due assessment**: the most recent anniversary `a ≤ today`. This is the only place ESTIMATED_DUE or ESTIMATE_ONLY can appear.
  2. **Running estimate**: today's W × 2.5%, labelled "projection for next anniversary [date]". Status HAWL_NOT_COMPLETED (amount 0, projection shown).
  3. **Previous anniversaries**: a list with date, base and amount. The app never infers whether they were paid (PAY-01).
- The user may pick another **as-of date**. If it is an anniversary, show that assessment; otherwise show a hypothetical snapshot labelled "not a due date".
- **Monthly breakdown** (brief "nice to have"): one hypothetical annual amount per Gregorian month-end (last 12 months plus today), labelled "Gregorian month-end snapshots — what would be due if assessed on this date". The values are never summed (SAFE-04). Hawl status is shown separately for each point.
- **Recalculation:** any add/edit/delete/import of an entry triggers Sure's own sync (`Entry#sync_account_later`, from the earliest changed date). The zakat page reads the re-materialised daily balances on the next request, so every anniversary, the hawl start and every monthly point after the changed date are recomputed. Nothing is cached in MVP.

## 6. Calendar decision
Choose deterministic civil/tabular Islamic calendar for MVP (engineering convention), not Umm al-Qura's Saudi administrative tables or a claim of Palestinian moon sighting. Umm al-Qura is useful for published dates but requires versioned tables; a Ruby gem may simplify conversion but no maintained gem was verified, so avoid dependency until tested. Implement integer Julian-day conversion using civil epoch JD 1948439.5, alternating 30/29-day months, leap years 2,5,7,10,13,16,18,21,24,26,29 in a 30-year cycle. Days before year y = 354*(y-1)+floor((3+11*y)/30); days before month m = ceil(29.5*(m-1)); add day-1. Invert by integer search, round-trip test. Anniversary = same Hijri month/day next year, clamp day 30 to 29 when necessary, label convention. The user may set the Hawl start using a Gregorian date picker with Hijri equivalent displayed. Store `zakat_profiles.override_start` and `override_reason`. Store Gregorian Date, not UTC midnight; use family time zone to determine today. Solar assessment is documented only, not implemented. Test 354/355 days, month 12 leap transition, round-trip epoch, leap-day clamp, timezone midnight. Validate against an independent calendar before release.

## 7. Asset classification and supported extensions
All values are dated, owned shares. Account subtype is a suggestion only. Unconfirmed classification is incomplete, not zero. Examples assume aggregate Nisab and Hawl conditions are met.

### Category contract

Allowed `category` values: `cash`, `personal_use`, `rental`, `trade`, `shares`, `crypto`, `gold`, `user_fraction`, `excluded`, `debt`. Allowed optional `purpose` values: `personal`, `rental`, `trade`, `investment`, `customary_jewellery`, `savings`, `managed_for_others`, `other`. Purpose explains intent; category controls calculation. Reject contradictory combinations. Null purpose is allowed where intent is immaterial.

| Sure type / subtype (suggestion; confirm actual keys locally) | Category | Rule |
|---|---|---|
| Depository | cash | A01 |
| Property / single_family_home | personal_use | A02 |
| Property / investment_property | rental; confirm intent | A03/A04 |
| Vehicle | personal_use (if held for sale → trade) | A02, A39 |
| Crypto | crypto (coin-type; other tokens ask) | A07, D7 |
| Investment / brokerage | ask purpose: trading → shares; income → user_fraction 0% (D6) | A05/A06 |
| Investment / gold | gold | A08/A09 |
| Investment / 401k, pension | user_fraction | A12 |
| Funds, silver, restricted assets, receivables | user_fraction | A10–A14 |
| OtherAsset or unknown subtype | ask user; no automatic category | A15 |
| Loan, CreditCard, OtherLiability | debt | DEBT-01 |

Persist only confirmed settings; an absent setting is incomplete. `cash`, `trade`, confirmed trading `shares`, and eligible `crypto` include the native account value; `personal_use`, `rental`, `excluded` include zero; `user_fraction` requires an explicit fraction 0–1 (zero, full or partial); `gold` uses native account value in P0, or fine weight valuation in P1, never both. Customary jewellery is classified `excluded`. `debt` is handled only by the liability calculation. Ownership fraction is independent of eligibility fraction. The MVP reads account-level end_balance only, never holdings separately.

| Rule | Asset / default treatment | Inputs, exception and example | Priority / basis |
|---|---|---|---|
| A01 | Depository, cash, wallet: include lawful owned balance | $12k -> $300; earmarked savings not automatically exempt; interest separated | P0 PS05/IIFA143 |
| A02 | Personal residence, car, equipment: exclude | confirmed use; resale stock instead market value | P0 PS property collection |
| A03 | Rental property: exclude principal | rent already received is counted in its cash account; never add rent separately | P0 PS collection p67 |
| A04 | Trade or savings land: market value | $100k -> $2,500; original intent and dated valuation; changed intent requires confirmation | P1 PS887/collection p66 |
| A05 | Trading shares: market value; income-oriented shares require purpose confirmation | $20k -> $500; confirm company-paid treatment; do not default income shares to full value; exclude duplicate cash/holdings | P0 PS11 pp1–2 |
| A06 | Income shares: **default 0% of share value**; dividends are counted in cash (PS11 adopted view; IIFA 28 Third). Optional: IIFA 121 underlying zakatable assets, or NZF 25% proxy | default $20k → $0; $20k × verified .30 → $150; NZF 25% → $125 | P0 default 0% (D6); alternatives user-chosen |
| A07 | Crypto: coin-type and resale crypto at market value, with the local-position note (D7) | $4k → $100; utility/staking/locked tokens: ask the user | P0 NZF 2023 (W); Palestinian Council 2017 did not permit trading Bitcoin (W, secondary report) |
| A08 | Savings gold: fine grams × dated price | 120g 21K = 105g fine × $100 -> $262.50; stones excluded; digital gold verify ownership | P0 native value / P1 physical detail; PS collection p65 |
| A09 | Customary permissible jewellery: exclude under local view | mixed/savings portion included when separately known; Hanafi alternative includes jewellery | P0 PS collection p65 |
| A10 | Silver bullion: fine grams × price | 600g × $1.20 = $720; aggregate under gold Nisab; no standalone silver threshold implemented | P0 user-chosen treatment; B1 background |
| A11 | Funds: underlying eligible fraction or trading market value | $10k × verified .40 -> $100; no arbitrary proxy for all ETFs | P0 user-chosen treatment; NZF/IIFA background |
| A12 | Pensions: not withdrawable → suggest 0% (B1 p62, D3); defined benefit → 0% (NZF); defined contribution → user fraction with NZF proxies | DC $10k × .25 → $62.50 | P0 user-chosen; NZF pensions (W); B1 p62 (S) |
| A13 | Restricted investment deposits: include owned balances/profits | $10k -> $250 despite withdrawal lock; unowned employer reserve not equivalent | P0 user-chosen treatment; IIFA143 |
| A14 | Receivables: collectible debt candidate | solvent debtor $10k -> $250; doubtful debt timing separately reviewed | P0 user-chosen treatment; IIFA1 partial passage |
| A15 | Other assets / liabilities | classify by actual purpose; unknown shown as unresolved | P0 safety |

### User-chosen treatments

- A06 and A10–A14: select exclude (0%), fully include (100%), or a custom percentage of native account value. Label the result “user-chosen treatment”.
- The NZF 25% equity proxy is context-specific, not a default for all funds or pensions. Company-paid Zakat and income-only share methods are not automated.
- Crypto: coin-type assets at market value under NZF (W), shown with the Palestinian Council's 2017 position on trading Bitcoin (D7); unusual token rights require confirmation. Pensions follow D3.
- Rent already received is counted in cash, never separately. No separate holdings valuation or dividend addition.
- Physical gold detail and trade land enhancements are P1. Do not present unsupported valuation as confirmed.

**Example:** $10,000 cash plus a $20,000 fund with a user-confirmed 25% eligible fraction gives $15,000 eligible assets and $375 annual estimate before debt, if Hawl is complete.

### 7A. Asset rules added from the supplied books (new in v0.5)

Additional `purpose` values: `rented_out`, `held_for_expenses`, `impermissible_income`, `inaccessible`. Purpose still only explains intent; category controls the calculation.

| Rule | Asset / case | Treatment | Source (S) | Priority |
|---|---|---|---|---|
| A16 | Jewellery that is rented out, or kept to be sold for living expenses | **Include** (category `gold`, fine weight × price). Not covered by the customary-use exclusion. | B1 p13 fn 1; B2 p77 (jewellery kept as savings or hoard → zakat, citing al-Nawawi) | P0 (purpose choice) |
| A17 | Gold or silver objects whose use is forbidden (vessels, men's gold items) | Include **by weight**, not crafted value | B1 p11; B2 p82–83 Q13–14 | P1 |
| A18 | White gold | Same as yellow gold (fine-weight rule) | B2 p78 Q3 | P0 (note) |
| A19 | Gemstones, pearls, diamonds in jewellery | No zakat unless held for trade; for trade, valued with the rest of the stock | B2 p78 Q3; B2 p82 Q13 | P0 (note) |
| A20 | Bank deposits: Islamic bank | Principal **and** profit, with profit following the principal's hawl | B2 p78–79 Q5 | P0 |
| A21 | Bank deposits: conventional, interest-bearing | Principal only; interest is not zakatable, must be disposed of, and **cannot** be counted as zakat | B2 p78–79 Q5; B2 p27 Q16 | P0 (warning); automatic split P2 |
| A22 | Interest-bearing bonds and similar certificates | Principal treated as a debt owed by a solvent party → zakatable every year (on redemption for past years if locked); interest disposed of | B2 p93 Q20 | P1 (user confirms principal) |
| A23 | Sukuk | Like trade goods: value and profit | B2 p94 Q22 | P1 |
| A24 | Shares: three cases | (a) Held for trading → market value on the due date (B2 p92 Q17; B1 p16). (b) Held for income → **zakat on dividends received**, after a hawl, *if the company's assets are fixed assets*; if the company itself holds trade goods → capital and profit (B2 p92 Q17, reporting the IIFA). (c) Company pays zakat on the shareholder's behalf → that replaces the shareholder's payment (B2 p92). (d) Shares sold mid-year → proceeds join cash (B2 p92). | B2 p92 Q17; B1 p16; PS11 and IIFA 28 (W) | P0 (a); (b) default 0% per D6; (c)–(d) docs |
| A25 | Money in an account with no specific owner (charity fund, family emergency fund, student fund) or an endowment to a non-specific group | **No zakat** → category `excluded`, purpose `managed_for_others` | B1 p5 fn 1; B2 p23 Q7, p36 Q4 | P0 |
| A26 | Custodial accounts legally owned by a child (Sure subtypes `ugma`, `utma`) | Not the user's wealth → ownership 0%. The child's own zakat (obligatory per the majority, paid by the guardian) is out of scope. | B1 p4; B2 p14 Q12, p20 Q2 | P0 (default suggestion) |
| A27 | Inaccessible wealth (confiscated, lost, frozen with no access) | Disputed. Hanafi: none. Maliki: one year on recovery. Shafi'i / one Hanbali view: all past years on recovery. → `user_fraction` with purpose `inaccessible`; suggested 0% now, with a reminder on recovery | B2 p23 Q9, p27–28 Q17 | P1 |
| A28 | Retirement money that cannot be withdrawn except under conditions | B1's position: **no zakat**, like a debt owed by an insolvent party. Differs from NZF (not in files). → `user_fraction`, suggested 0% when the user confirms it cannot be withdrawn. | B1 p62 | P0 (suggestion) |
| A29 | Compensation held by the state (e.g. expropriated land) not yet received | No zakat until received; on receipt, a new hawl (Ibn Baz) or one year (Ibn 'Uthaymin) | B1 p62 | Docs only |
| A30 | Advance rent received | Disputed: Hanbali → all of it zakatable after a hawl; Maliki/Shafi'i → only the part already earned (B2 p28 Q18). B1 p17: rent received in advance is zakatable only if it stays a year. **MVP:** rent is in a cash account and counted there (A03), which is the Hanbali outcome; disclose. | B2 p28 Q18; B1 p17 | Docs + note |
| A31 | Deferred dowry (مؤخر الصداق) owed to the user | A receivable. If due only on death or divorce → no zakat until received (B2 p35 Q1). Otherwise follow receivable rules (8A). | B2 p35 Q1–2 | Docs; user_fraction |
| A32 | Money paid for a property purchase not yet transferred | Seller who has received the money pays zakat on it; buyer who still holds the money pays zakat on it. In Sure the money sits in whichever account holds it, so no special handling. | B2 p26 Q13; p28 Q19 | Docs |
| A33 | Mudaraba (money given to someone to trade with) | Owner pays zakat on capital and his share of profit; the worker's share before division is not zakatable for the worker (majority) | B1 p5 fn 1; B2 p91 Q16 | Docs; unsupported |
| A34 | Rotating savings group (جمعية الموظفين) | **Conflict:** B1 p65 → no zakat (treated as a deferred loan); B2 p37 Q6 → the payer holds a receivable (zakatable if the others are solvent), and the receiver's debt offsets. → Unsupported; documented; user_fraction. | B1 p64–65; B2 p37–38 Q6 | Unsupported |
| A35 | Demonetized currency or collectible coins/notes | Gold/silver coins → zakat by weight always. Other demonetized money → no zakat, unless held for trade (trade goods) or it still has a market value as a collection (zakat on value, Ibn 'Uthaymin) | B1 p12; B2 p80–81 Q9 | Docs |
| A36 | Money held in different countries | Combined as one wealth (non-livestock) | B2 p38 Q7 | P0 (already the aggregate design) |
| A37 | Jointly owned money | Majority: each partner's own share must reach nisab; Shafi'i treats mixed wealth as one. MVP follows the majority: individual share (OWN rule). | B2 p22 Q6, p36–37 Q5, p90 Q14 | P0 |
| A39 | Vehicle or other asset held for sale (dealer stock, a car bought to resell) | `trade`: market value on the anniversary; personal use stays excluded | B1 p16 fn 2–3; B2 p84 Q1; PS13 p67 (inventory) | P0 |
| A40 | Business inventory with no Sure account type | Create an `OtherAsset` account holding the inventory's market value, category `trade`; debts of the business entered as liability accounts with due amounts | PS13 p67; B1 p16; B2 p88–89 | P0 (no new table) |
| A41 | Retirement account where the user can withdraw with a penalty or tax | `user_fraction` = (balance − penalty − tax) ÷ balance, entered by the user; or 0% if not withdrawable (D3) | B1 p62; NZF pensions | P0 (fraction) |
| A38 | Unlawful income (theft, bribery, interest, forbidden trade) | Not owned → not zakatable; must be returned or disposed of; paying zakat does not purify it. Doubtful (not known to be forbidden) money: zakat is valid. | B2 p27 Q16, p72–73 Q1–2; B1 p58 | P0 (`excluded`, purpose `impermissible_income`) |

#### Sure subtype → suggested category (complete list for the keys in the pinned repository)

The keys below are the actual `SUBTYPES` keys at commit `fc05655`. They are suggestions only; the user confirms.

| Sure type | Subtype keys | Suggested category | Basis |
|---|---|---|---|
| Depository | `cash`, `checking`, `savings`, `money_market`, `cd` | `cash` (interest note for conventional) | A01, A20–A21 |
| Depository | `hsa` | `user_fraction` (withdrawal restricted; same treatment as Investment `hsa`) | A13, A28 |
| Investment | `brokerage`, `indian_stocks`, `indian_equity`, `indian_etf`, `mutual_fund` | ask purpose: trading → `shares` (market value); income → `user_fraction` 0% (D6); mixed funds → `user_fraction` | A24, A11 |
| Investment | `gold`, `gold_etf`, `gold_mf`, `sgb` | `gold` (native value) | A08, B2 p21 |
| Investment | `fd`, `rd`, `cash_management`, `pomis`, `scss`, `nsc`, `kvp` | `cash` (principal; interest note) | A21–A22 |
| Investment | `g_sec`, `sdl`, `corporate_bond`, `infrastructure_bond`, `tax_free_bond` | `cash` (principal of interest-bearing bond) | A22 |
| Investment | `401k`, `roth_401k`, `403b`, `457b`, `tsp`, `ira`, `roth_ira`, `sep_ira`, `simple_ira`, `pension`, `retirement`, `workplace_pension_uk`, `sipp`, `lisa`, `rrsp`, `rrif`, `lira`, `lif`, `lrif`, `prif`, `rlif`, `dpsp`, `prpp`, `rdsp`, `super`, `smsf`, `epf`, `ppf`, `nps`, `apy`, `pillar_3a`, `riester` | `user_fraction` (suggest 0% if not withdrawable) | A28, A12 |
| Investment | `529_plan`, `resp`, `fhsa`, `ssy`, `hsa`, `isa`, `tfsa`, `pea`, `assurance_vie`, `life_insurance`, `angel`, `trust`, `other` | `user_fraction` (ask; no automatic rule) | A15 |
| Investment | `ugma`, `utma` | ownership 0% (child's property) | A26 |
| Crypto | `wallet`, `exchange` | `crypto` for coin-type assets (D7); other tokens: ask | A07 |
| Property | `single_family_home`, `condominium`, `townhouse`, `apartment` | `personal_use` | A02 |
| Property | `second_home`, `multi_family_home` | ask: `personal_use` / `rental` / `trade` (no default) | A02–A04 |
| Property | `investment_property`, `commercial`, `plot`, `agri_land` | ask: `rental` / `trade` / `personal_use` | A03–A04 |
| Vehicle | — | `personal_use`; `trade` if held for sale | A02, A39 |
| OtherAsset | — | ask | A15 |
| Loan, CreditCard, OtherLiability | all | `debt` | DEBT-01 |

## 8. Debt, ownership and assessment

### Deductible debt (P0)
- Deduct only user-confirmed currently due, unpaid eligible amounts, multiplied by the user's liability share. PS05 cites Council 2/95; operational details require scholarly review.
- Liability balances are positive amounts owed in Sure. Do not negate them again or include them as assets. Negative cash classified as overdraft is handled once as debt.
- Blank due amount is incomplete; explicit zero is valid. Require confirmation timestamp. Do not use debt in Hawl detection.
- For historical snapshots, today's confirmed due amount is only a scenario deduction, not evidence of historical liabilities. Label this on the chart and results.

### Suggestions, not automatic deductions
- Credit card: current outstanding balance as a starting suggestion.
- Loan: next scheduled payment using `payment_breakdown(as_of:)` after validating the returned structure. User confirms actual eligible unpaid amount; schedule is not proof of liability due.

### Not supported
- Automatic deduction of full outstanding loans, future installments, interest, hypothetical living costs or already paid amounts.
- Automatic receivable timing, unpaid salary rules, interest disposal, or company-paid Zakat adjustments. Receivables use user-chosen asset treatment (A14); unresolved material amounts must be disclosed.

### Individual ownership
- Scope accounts to Current.family and Account.accessible_by(Current.user). Access is not beneficial ownership.
- Confirm personal ownership, explicitly split joint accounts, and use zero for assets managed for others. Debt liability share is separate from asset eligibility.
- Never expose another user's private settings or unauthorized balances, including through totals. Current settings apply to all dates; no historical classification or ownership changes are stored.

### Formula and status precedence

`A(d) = sum(eligible native value × ownership fraction × dated FX)`

`D(d) = sum(confirmed eligible due amount × liability share × dated FX)`

`W(d) = max(0, A(d) - D(d))`; `N(d) = 85 × fine gold price per gram`.

Use BigDecimal; round final amount half-up to currency minor units. Hawl compares A to N; assessment compares W to N. Evaluate the following in order (first match wins):

| Status | Condition | Final amount |
|---|---|---|
| PENDING_DATA | Relevant sync running | null |
| INCOMPLETE_DATA | Required current inputs missing, sync failed, or historical evidence insufficient to establish a candidate | null |
| BELOW_NISAB | Complete current inputs; W < N | 0 |
| HAWL_NOT_COMPLETED | Known or candidate start has not reached anniversary | 0 |
| ESTIMATE_ONLY | Candidate anniversary completed, history_starts_above_nisab true, no valid override | null; hypothetical W × .025 |
| ESTIMATED_DUE | Completed supported or valid user-attested Hawl and W >= N | W × .025 |

For a known current below-Nisab result, missing historical continuity alone does not prevent BELOW_NISAB; the incomplete check concerns historical evidence only when W >= N. Remove REVIEW_REQUIRED: unconfirmed ambiguous assets are INCOMPLETE_DATA. Monthly chart values are hypothetical annual amounts regardless of Hawl status, provided snapshot inputs are complete; never sum them. No payment or arrears inference.

**Example:** $30,000 cash, $100,000 mortgage outstanding, $500 confirmed due: W=$29,500, estimate=$737.50 if Hawl is complete. The $100,000 balance is not deducted.

### 8A. Debts and receivables: what the supplied books add (new in v0.5)

**Debts the user owes (DEBT-01 refinements)**

- **Positions.** Majority: debt reduces the zakatable wealth (Hanbali relying on 'Uthman's sermon: "this is your zakat month; whoever owes a debt, let him pay it, then pay zakat on the rest"). Shafi'i: debt does not prevent zakat. Maliki (per B1): debt affects only "hidden" wealth such as money (B1 p62–63; B2 p25 Q12). Which debts count: Hanafi → any debt with a human claimant, **due or deferred**, including a deferred dowry; Hanbali → human debt absolutely (B2 p26 Q14).
- **Conditions B1 attaches to the deduction** (B1 p63, author's preferred view):
  1. the debt must be **due now** (حالّ); a deferred debt has no effect, which matches v0.4's "currently due only";
  2. the debtor must have **no other (non-zakatable) assets** from which the debt could be paid;
  3. the debt must **not** have been taken for luxuries or for trade.
- **Offset against surplus assets.** B2 p138 (in a worked trade case): subtract debts, *unless* the person owns non-zakatable assets beyond basic needs; those are set against the debt so that the zakatable wealth stays intact.
- **Consequence for the app:** conditions 2–3 cannot be read from Sure data. **Decision D1 (section 20).** Until it is decided, the due-amount confirmation screen shows both conditions as an informational checklist, and the deduction stays as the user confirms it.
- **Unpaid zakat from a previous year as a debt.** Hanafi counts unpaid zakat as a debt that reduces later zakat (B2 p26 Q14). Others differ. **Decision D2 (section 20).** Until decided: previous anniversaries are shown separately and are never deducted automatically.

**Money owed to the user (receivables; A14 refinements)**

| Case | Positions | Source |
|---|---|---|
| Not yet due (deferred or instalments) | B1 author, Ibn Taymiyya, Ibn Hazm: no zakat until due. Majority does not distinguish. Hanbali/Shafi'i: treat like a debt owed by an insolvent party → all past years on receipt. | B1 p61; B2 p25 Q11 |
| Due, owed by a solvent, willing debtor | Zakat every year. Hanafi/Hanbali: may wait until received, then pay for all past years; Shafi'i: pay each year. IIFA resolution (quoted in B1): every year. | B1 p61; B2 p24 Q10 |
| Due, owed by an insolvent, denying or delaying debtor | B1 author: no zakat (like lost wealth). IIFA: after one hawl from receipt. Shafi'i: all past years on receipt. Maliki: one year on receipt. Hanafi: none. | B1 p61; B2 p25 |
| Debt owed by one's father | Some scholars: no zakat (cannot be demanded); B1's shaykh: precaution is to pay if the father is wealthy. | B1 p62 |
| Writing off a poor person's debt and counting it as zakat | Not valid per the majority (B2 p26 Q15; B1 p63, with a minority view from Ibn Taymiyya). The app must never offer "count this write-off as zakat". | B2 p26–27 Q15; B1 p63 |

MVP behaviour does not change: receivables are `user_fraction` (A14).

**Debt-deduction methods considered (documented, not selectable in MVP):** (1) deduct all debts (Hanafi/Hanbali, B2 p26 Q14); (2) deduct nothing (Shafi'i, B2 p25 Q12); (3) deduct the next 12 months of instalments (common contemporary practice). **Adopted:** deduct only debt that is due now, because PS05 (Council 2/95) states that non-due obligations do not prevent zakat. Option 3 contradicts PS05 and is therefore not offered under `ps_local_v1`. The table above becomes the help text beside that choice.

### 8B. Rules that apply after zakat becomes due (new in v0.5; documentation and future payment tracking)

| Rule | Content | Source | App consequence |
|---|---|---|---|
| PAY-01 | Zakat that became due stays owed, even if the wealth is later lost, and it does not expire with time; missed years must all be paid. (Maliki/Shafi'i: if lost after the due date *before* it could be paid, and without negligence, it is not owed.) | B1 p58, p60; B2 p13 Q8–Q9, p38–39 Q8 | Past anniversaries are listed as "assessed on [date]", never silently dropped; no payment status is inferred |
| PAY-02 | Advance payment is permitted after owning nisab (Hanbali: up to two years; Shafi'i: one year). At the next anniversary: wealth unchanged → the advance suffices; wealth increased → pay only on the increase; wealth decreased → the advance counts as ordinary charity | B1 p56; B2 p17 Q3 | Basis for pooled cash (5A); future payment tracking |
| PAY-03 | Paying more than due with the intention of zakat may be counted toward next year | B2 p142 Q2 | Future payment tracking |
| PAY-04 | Taxes and government levies cannot be counted as zakat | B2 p140 Q1 | Never auto-match tax transactions as zakat payments |
| PAY-05 | If unsure whether zakat was paid → pay it | B2 p16 Q2 | Unconfirmed payment = unpaid |
| PAY-06 | Zakat needs intention; no one pays on another's behalf without permission; a stolen or lost sum cannot be counted as zakat | B1 p55; B2 p39 Q10, p137 | The app never marks anything as paid on its own |
| PAY-07 | Zakat is due promptly once due; delay only for a valid need (short delay to Ramadan acceptable per the Permanent Committee) | B1 p55; B2 p17 Q4 | Show the due date; no reminders logic in MVP |
| PAY-08 | Zakat al-mal follows the location of the wealth | B1 p57; B2 p90 Q13 | Docs only |

## 9. Repository evidence and integration contract
Team-verified checkout: `fc05655241c5e77784a5c0d7409d58169d0cde19`. Source line numbers below are supplied by the team, not independently rechecked in this edit.

| Capability | Source | Contract |
|---|---|---|
| Account access | app/models/account.rb:121 `Account.accessible_by(user)` | intersect Current.family and Current.user access |
| Daily balances | db/schema.rb:251–275 | end_balance, currency, date; unique account/date/currency |
| Daily materialization | app/models/balance/forward_calculator.rb | daily rows from first record through today |
| Sync state | app/models/concerns/syncable.rb:9 `syncing?`, :94 `sync_error` | pending and failure checks |
| Liability sign | app/models/balance/forward_calculator.rb around line 150 | positive amount owed |
| Async sync | app/models/entry.rb:513 `Entry#sync_account_later` | native recalculation after mutation |
| Dated FX | lib/money.rb:91 `Money#exchange_to(currency, date:)` | validate fallback and missing-rate behavior |
| FX gap-fill | app/models/exchange_rate/importer.rb:56–75 | stored daily rates carry the last value forward over weekends and holidays (LOCF); batch-load `exchange_rates` for the date range instead of calling `exchange_to` per day |
| Metals | config/currencies.yml:1278 XAG, :1292 XAU | registry confirmed; provider history still to test |
| Loan | app/models/loan.rb:406 `amortization_schedule`, :562 `payment_breakdown(as_of:)` | suggest next payment, user confirms actual eligible due amount |
| Timezone | families schema | use family-local date |
| Tests | Minitest + fixtures | `bin/rails test` |
| Conventions | AGENTS.md (team review) | models/POROs, no services folder |

Pinned source: https://github.com/we-promise/sure/tree/fc05655241c5e77784a5c0d7409d58169d0cde19 . Remaining gates: trace actual create/edit/delete/import callbacks, runtime sync transitions, FX precision and fallback, and currency aggregation. Do not claim runtime tests passed.

## 10. Concrete persistence specification
Three proposed tables, UUID PKs and nonnull timestamps; confirm migration version and FK types locally. `!` nonnull, `?` nullable. Use decimals, not floats.

| Table | Columns beyond id/timestamps | Constraints |
|---|---|---|
| zakat_profiles | user_id UUID!, policy_version string! default ps_local_v1, currency string!, override_start date?, override_reason text? | unique user_id; FK users cascade; valid currency; override requires reason |
| zakat_account_settings | zakat_profile_id UUID!, account_id UUID!, category string! (section 7 enum), purpose string? (section 7 enum), ownership_fraction decimal(9,6)?, eligible_fraction decimal(9,6)?, gold_weight decimal(18,6)?, gold_karat decimal(5,2)?, due_amount decimal(19,4)?, due_confirmed_at datetime?, excluded_amount decimal(19,4)? (interest or other non-owned amount inside the balance, in account currency), excluded_reason string? | unique(profile,account); both FKs cascade; fractions 0..1; karat >0 <=24; weight, due amount and excluded amount >=0; excluded amount ≤ balance at use time, else INCOMPLETE_DATA |
| zakat_metal_prices | family_id UUID!, metal string! default gold, price_per_gram decimal(24,10)!, currency string!, price_date date!, source string! | FK family cascade; unique(family,metal,currency,price_date); positive price; gold only in MVP |

Migration order profiles → settings → metal prices; rollback reverse. Use `create_table ..., id: :uuid`, UUID references with foreign keys and cascade, unique indexes and `add_check_constraint`. No effective dates or overlap constraints. No debt observation or payment table. Payments are future work. Liability accounts alone accept due_amount, in native account currency; blank is incomplete, explicit zero valid; confirmation timestamp required for nonblank amount. Credit cards suggest current balance; loans suggest next scheduled payment via payment_breakdown(as_of:); neither is automatically deductible. User confirms eligible unpaid amount, excluding interest and future principal. Current due amount applies only to assessment snapshots, not Hawl detection; current ownership/classification apply to all dates as an explicitly labeled scenario; no historical settings or debt evidence stored. Recheck authorization every read/write. Account deletion cascades settings; missing deleted history is not fabricated. Profile deletion removes private settings, not shared prices. Metal prices are family-scoped public valuation inputs: authorize family members to read and authorized family editors to write, scope every lookup to Current.family, and validate source/date/currency. Family deletion cascades quotes. Changes affect all family assessments; disclose shared editing. Never include private account data in quote records.

```mermaid
erDiagram
 USER ||--o| ZAKAT_PROFILE : owns
 ZAKAT_PROFILE ||--o{ ZAKAT_ACCOUNT_SETTING : configures
 ACCOUNT ||--o{ ZAKAT_ACCOUNT_SETTING : references
 FAMILY ||--o{ ZAKAT_METAL_PRICE : records
 ACCOUNT ||--o{ BALANCE : existing_history
```

## 11. Domain architecture and historical refresh
Domain logic lives in `app/models/zakat/` as plain Ruby objects; no services folder. ActiveRecord persistence models are separate. Five domain classes:

| Class | Responsibility |
|---|---|
| Zakat::Calendar | tabular Hijri conversion and anniversary |
| Zakat::WealthSeries | authorized balances, current settings, dated FX, monthly snapshots |
| Zakat::HawlDetector | continuous threshold scan and override |
| Zakat::Calculator | pure BigDecimal arithmetic, statuses and explanations |
| Zakat::PriceBook | dated gold lookup, carry-forward and stale warning |

Thin controller uses Current.user and Current.family; GET assessment, PATCH settings with CSRF and strong parameters. Preview gating: `before_action :require_preview_features!`, `preview_gated_nav_item`, DS::Pill “Preview”. Use DS::* components, functional colour tokens, icon helper and `t()` for all UI text. Verify exact helper signatures locally. Return line values, ownership, eligibility, price/FX dates, source, warnings, status, hypothetical amount, two Hawl flags and policy version.

Batch-load authorized daily balances and current settings; prefetch unique currency/date pairs. No duplicate ledger or persistent cache. Reuse native async sync; `syncing?` yields PENDING_DATA; `sync_error` yields INCOMPLETE_DATA with a failure banner, not a definitive fresh result. Refresh after committed success via existing Turbo pattern or explicit reload. Recheck scope and sync state before returning. Backdated edits affect old/new dates onward and Hawl. Monthly series is labeled “Gregorian month-end snapshots” and uses last 12 completed Gregorian month ends plus current date, each hypothetical annual estimate, never summed; missing FX/price produces null. Historical debt and classifications are current-setting scenarios, clearly labeled. No LLM at runtime.

## 12. Product design and acceptance criteria
Entry point: proposed Zakat item in existing finance navigation, verify partial locally. Onboarding: (1) discover accessible accounts automatically, (2) bulk confirm suggested ownership/classification, (3) show fixed policy and calendar, (4) show detected Hawl and coverage; override optional, (5) show dashboard. Ask for missing facts only. Never infer religion or share profile with family. Show known subtotal even when a single asset needs review; keep final amount unavailable when material uncertainty exists.

```text
ZAKAT | Assessment date [date] | Currency [ILS] | Method [details]
Estimated annual amount      Eligible wealth       Nisab
Hawl: detected start / next anniversary / history flags / edit
[Pending sync or missing-data warning if applicable]
Accounts: included | excluded | needs information
Name | dated value | owned share | eligible value | rule | edit
Deductions: confirmed due amounts only
Gregorian month-end snapshots: hypothetical annual estimates, not installments
Sources and assumptions | Refresh
```

Acceptance: authorized accounts auto-populate; cash values not manually reentered; shared accounts require share; explanation expands to rule and source; historical date changes values and threshold; missing data shows reason and known subtotal; pending sync does not present stale result as current; backdated transaction changes affected months after sync; user-chosen treatment labeled; keyboard-accessible forms, escaped labels, currency formatting and responsive existing UI. No new frontend framework.

## 13. Demo plan (five minutes)
Implement `rake zakat:demo` as a deterministic, safe-to-rerun development-only task creating a dedicated demo user, savings crossing Nisab about 13 lunar months ago, checking, personal home, loan with confirmed due amount, crypto wallet and sourced gold prices. Never reset unrelated users or production data. Use a real dated gold quote from a named market source; record date, unit, currency and source URL. Obtain it before rehearsal and choose fixture balances relative to that threshold. Use the dated Kitco observation and historical monthly dataset in section 19; Kitco is an alternative to WGC/LBMA, not their benchmark. $100/g is reserved for tests. Use historical observations on or before the crossing and assessment dates, not a present quote backfilled into history. Clearly label stale carry-forward. Compute expected demo totals from the actual fixture before rehearsal.

| Time | Demonstration |
|---|---|
| 0:00–0:35 | Existing accounts and methodology |
| 0:35–1:15 | Automatic discovery, ownership and classification |
| 1:15–2:00 | Detected Hawl, dated Nisab and explained assessment |
| 2:00–2:45 | Monthly estimates and provenance |
| 2:45–3:45 | Backdated deposit/edit; pending sync then refreshed result |
| 3:45–4:25 | Income shares (0% default), crypto with local note, user-chosen treatment |
| 4:25–5:00 | Architecture, tests and limitations |

Preflight fixture and sync. If job slow, show pending state honestly. Only demonstrate implemented features.

### Formal rulebook (stable test identifiers)

| ID | Contract / evidence |
|---|---|
| NIS-01 | 85g fine gold; dated carry-forward, stale warning after 31 days; PS02 and engineering convention |
| NIS-02 | Equality qualifies; threshold not deducted; section 8 arithmetic and rounding |
| HWL-01 | Continuous asset-only threshold scan, known dips reset, unknown history and overrides; section 5 project policy |
| HWL-02 | Pooled cash and same-owner transfers; PS11 for shares, extension assumed |
| HWL-03 | Tabular lunar anniversary and family-local date; section 6 engineering choice |
| A01–A15 | Each individual asset rule is defined in section 7; source and priority are in that table |
| DEBT-01 | Confirmed due unpaid eligible amount only, assessment date only; PS05 and section 8 |
| FX-01 | Dated conversion; missing rates never silently replaced |
| SAFE-01 | Individual beneficial ownership and access control; sections 8–10 |
| SAFE-02 | Account-level balances only; no separate holdings, rent or transfer duplication |
| SAFE-03 | Status precedence and missing data; section 8 |
| SAFE-04 | Native sync refresh, historical scenarios, Gregorian snapshots never summed; section 11 |
| SAFE-05 | Validate inputs, uniqueness, family quote scope and no future price; sections 4, 10 |
| A16–A38 | Source-derived asset rules; section 7A |
| PAY-01–PAY-08 | After-due rules (documentation and future payment tracking); section 8B |
| ASSESS-01 | Anniversary-based assessment, running estimate, monthly snapshots; section 5B |

## 14. Tests and release gates
All examples hypothetical; expected results are test oracles, not executed tests. Retain baseline arithmetic cases below with revised Hawl/crypto expectations. Use Minitest and fixtures. Test actual CRUD/import and job execution, not fabricated balance changes alone.

Priority labels follow the requested 22 P0 tests; T35 removed. Future cases are not release claims. T40 documents a nonimplemented alternative. All cases use USD, hypothetical gold $100/g, N=$8500, confirmed hawl and complete inputs unless specified. Expected values are design oracles, not executed tests. Warnings none unless stated.
| ID | Rules | Input → expected output | Reason/warning |
|---|---|---|---|
| T01 (P0) | NIS-02 A01 DEBT-01 | cash 12000 + savings 8000 − due 1000 → 475 | aggregate |
| T02 (P0) | NIS-01 | gold $100/g → 8500 | 85g |
| T03 (P0) | NIS-02 | 8500 → 212.50 | equality |
| T04 (P0) | NIS-02 | 8499.99 → 0 | below |
| T05 (P0) | NIS-02 | 8500.01 → 212.50 rounded | no threshold subtraction |
| T06 (P0) | HWL-01 | 10000, first covered day above Nisab, candidate anniversary completed, no override → ESTIMATE_ONLY, null; hypothetical 250 | estimate only |
| T07 (P0) | HWL-01 | 10000, hawl not complete → 0 | not completed |
| T08 (Future) | HWL-01 | 10000, dip → continuous reset; gifts pooled | policy distinction |
| T09 (P0) | HWL-02 | transfer 2000 between own accounts, total 10000 → 250 | no duplicate |
| T10 (Future) | A01 | restricted 10000 no confirmed user fraction → null | incomplete |
| T11 (P0) | A02 | house 150000, cash 10000 → 250 | personal exclusion |
| T12 (Future) | A09 | customary jewellery 120g, cash 10000 → 250 | local exclusion |
| T13 (Future) | A08 | 120g 21K savings gold → 105g fine, 10500, 262.50 | P1 conditional |
| T14 (Future) | A03 | rental 150000, retained rent in cash 12000 → 300 | count rent once |
| T15 (Future) | A04 | trade land cost 50000, market 100000 → 2500 | P1 market value |
| T16 (Future) | A05 | trading shares 40000 → 1000 | P0 category; company-paid adjustment not automated |
| T17 (Future) | A07 SAFE-03 | cash 10000 + unclassified token → null | incomplete, partial 250 not final |
| T18 (P0) | SAFE-01 | shared 20000 × .5 → 250 | beneficial share |
| T19 (P0) | DEBT-01 | cash 30000, mortgage 100000, due 500 → 737.50 | no future debt deduction |
| T20 (Future) | A14 | receivable 10000 without confirmed fraction → null | incomplete |
| T21 (Future) | A01 | bank 10000 with material unseparated interest → incomplete until lawful amount established | automatic interest adjustment future |
| T22 (P0) | FX-01 SAFE-03 | USD 5000 + ILS 10000 × .28 + JOD 2000 × 1.41 → 10620, 265.50; missing FX → null | no silent 1 |
| T23 (Future) | SAFE-05 | negative ownership or NaN → reject; 8500.20 × .025 = 212.505 → 212.51 | decimal rounding |
| T24 (P0) | SAFE-04 | past 10000 + backdated deposit 2000 → 300 after sync | earlier snapshot changes |
| T25 (P0) | SAFE-04 | edit deposit to 1000 → 275 | recompute |
| T26 (P0) | SAFE-04 | delete deposit → 250 | recompute |
| T27 (Future) | SAFE-04 | import deposit 4000 → 350; pending sync → pending | no stale final |
| T28 (Future) | SAFE-04 | share changed from .5 to 1 on 20000 → past and current 500 | current settings scenario |
| T29 (P0) | SAFE-01 | request other user's account → deny | no data leak |
| T30 (Future) | SAFE-02 | holding and aggregate both represent same 10000 → 250 once | holdings never queried |
| T31 (Future) | SAFE-04 | 12 monthly estimates of 250 → display 12 snapshots, no 3000 due | annual estimate |
| T32 (Future) | SAFE-05 | past price 100, current 120 → past N8500 not 10200; missing past price → null | no lookahead |

| ID | Rules | Scenario | Expected |
|---|---|---|---|
| T33 (P0) | HWL-01 | below threshold then crossing, full complete lunar year | detected crossing and anniversary |
| T34 (P0) | HWL-01 SAFE-03 | first recorded day above threshold | history_starts_above_nisab=true, suggest date only; completed candidate is ESTIMATE_ONLY without override |
| T36 (P0) | HWL-01 | positive dip then recovery | continuous reset |
| T37 (P0) | HWL-01 | zero wealth midyear | continuous reset |
| T38 (P0) | HWL-03 | 354/355-day tabular anniversaries | exact calendar dates, not fixed day count |
| T39 (P0) | HWL-03 | Hijri month 12 day 30 to common year | clamp 29, disclose |
| T40 (Future) | HWL-03 | Gregorian Feb 29 anniversary | Feb 28; $10k × .02577 = $257.70 |
| T41 (P0) | A07 D7 | coin-type crypto $4k plus cash $10k | $350, NZF label and local-position note |
| T42 (P0) | A05 A06 D6 | income shares $20k + cash $10k | default: share value 0% → $250; if user picks IIFA 121 with verified 30% → $400 ($16,000 base); never silently $20k |
| T43 (Future) | A06 | NZF equity proxy $20k | $125 contribution, explicitly labeled |
| T44 (Future) | A12 | DC equity pension $10k × .25 | $62.50 contribution; DB excluded under NZF |
| T45 (Future) | A13 | restricted owned investment $10k | $250 if threshold/Hawl met |
| T46 (Future) | A10 | silver 600g × $1.20 | $720 eligible if fully included; aggregate gold Nisab applies |
| T47 (Future) | DEBT-01 | schedule says $500, already paid | no deduction |
| T48 (Future) | SAFE-01 | accessible account with 0% beneficial share | excluded, no ownership inference |
| T49 (Future) | SAFE-01 | revoked share during refresh | deny or recompute scoped result, no leak |
| T50 (Future) | SAFE-05 | duplicate profile/account setting | reject duplicate |
| T51 (Future) | SAFE-04 | classification changed today | all dates use current classification; disclose scenario |
| T52 (Future) | SAFE-03 SAFE-04 | sync failed or pending | INCOMPLETE_DATA or PENDING_DATA respectively |
| T53 (Future) | FX-01 | monthly missing FX rate | null chart point, no zero |
| T54 (Future) | HWL-01 SAFE-04 | backdated crossing changes | recompute Hawl and monthly estimates |
| T55 (Future) | SAFE-02 | account with holdings and total | read end_balance only; holdings not queried |
| T56 (Future) | HWL-01 | user override before history | user_override=true; earlier history not verified |
| T57 (Future) | SAFE-05 | family metal quote request | same-family authorized read allowed; cross-family denied |
| T58 (Future) | HWL-03 | current day timezone boundary | correct family-local date |
| T59 (Future) | DEBT-01 SAFE-03 | blank due_amount | incomplete, not zero |
| T60 (Future) | SAFE-04 | account deletion | historical unavailable if no source remains |

Additional regression cases (P0 contract checks, beyond the original 22 priority cases):

| ID | Rules | Scenario | Expected |
|---|---|---|---|
| T61 (P0) | HWL-01 DEBT-01 | Assets $10k throughout, current debt $2k | Hawl not reset; assessment BELOW_NISAB |
| T62 (P0) | NIS-01 | 32-day-old quote; no newer quote | calculate with stale warning; no earlier quote yields incomplete |
| T63 (P0) | A15 SAFE-05 | invalid category or unconfirmed user fraction | reject invalid enum; incomplete for absent setting |
| T64 (P0) | SAFE-03 | sync pending and missing inputs | PENDING_DATA wins; failed sync yields INCOMPLETE_DATA |
| T65 (P0) | SAFE-05 | shared family quote lookup | same-family allowed, cross-family denied |
| T66 (P0) | HWL-01 | override predates observed dip | reject override; use observed reset |

Source-derived cases added in v0.5 (gold $100/g, N = $8,500, USD, complete inputs unless stated; arithmetic checked):

| ID | Rules | Scenario | Expected | Source |
|---|---|---|---|---|
| T67 (P0) | NIS-01 A08 | 97.14 g of 21K gold alone; then 97.15 g | 97.14 × 21/24 = 84.9975 g fine → below nisab; 97.15 × 21/24 = 85.00625 g → meets nisab. Use exact decimals; the books' "97.14 g" is a rounded figure. | B1 p8; B2 p21 |
| T68 (P0) | HWL-01 HWL-02 FX-01 | $10,000 held all year; converted to ILS in month 6 at a rate equal to the assessment rate | A unchanged → hawl continues → $250 | B2 p81 Q11 |
| T69 (P0) | HWL-01 A24 | $10,000 cash moved into trading shares in month 6; shares worth $10,400 at the anniversary | Hawl continues → $260 | B1 p17; B2 p87 Q8 |
| T70 (P0) | HWL-01 A02 | $10,000; $3,000 spent on a car (personal use) in month 6 | A = $7,000 < N → hawl resets; nothing due at the original anniversary; a new hawl starts when A ≥ N again | B1 p4, p6; B2 p30 Q23 |
| T71 (P0) | A21 SAFE-03 | Conventional account $10,000 including $400 interest the user confirmed | Base $9,600 → $240; warning: the $400 must be disposed of and is not zakat | B2 p78–79 Q5 |
| T72 (P0) | A16 | 120 g 21K jewellery rented out | 105 g fine × $100 = $10,500 → $262.50 (not excluded as customary use) | B1 p13 fn 1 |
| T73 (P0) | A20 HWL-01 | Islamic-bank deposit $10,000 + $300 profit credited in month 8 | Profit follows principal → $10,300 → $257.50 | B2 p79 Q5 |
| T74 (P0) | HWL-02 PAY-02 | Hawl began with $9,000; salary $3,000 received one month before the anniversary | Pooled: $12,000 → $300; explanation states that $75 (= $3,000 × 2.5%) is advance payment under the majority view | B1 p6, p56; B2 p31 Q25 |
| T75 (P0) | A26 OWN | `utma` account $5,000 + own cash $10,000 | Custodial account ownership 0% → $250 | B1 p4; B2 p14 Q12 |
| T76 (P0) | A25 | Family emergency fund $20,000 (`managed_for_others`) + own cash $10,000 | $250 | B1 p5 fn 1 |
| T77 (P1) | 5A anti-evasion | Outflow of 40% of A in the last 30 days before an anniversary | Result follows the balances; neutral note only; no inference | B2 p16 Q1, p88 Q10 |
| T78 (P0) | A28 | `401k` $50,000, user confirms it cannot be withdrawn; own cash $10,000 | Suggested 0% → $250; if the user chooses 100% → $60,000 → $1,500 | B1 p62 |
| T79 (Future) | PAY-04 | Tax payment transaction | Never offered as a zakat payment | B2 p140 Q1 |
| T80 (Blocked D1) | DEBT-01 8A | Cash $20,000; due debt $5,000; user owns a surplus non-zakatable asset ≥ $5,000 | Scenario shown: offset view → $500; plain deduction → $375; no definitive result until D1 | B1 p63; B2 p138 |
| T82 (P0) | A39 | Car held for sale worth $12,000 + cash $5,000 | $17,000 → $425 | B1 p16 |
| T83 (P0) | A40 | Inventory `OtherAsset` $30,000 (trade) + cash $10,000 − due supplier debt $5,000 | $35,000 → $875 | PS13 p67 |
| T84 (P0) | A41 | 401k $50,000, user enters net 70% after penalty/tax, + cash $10,000 | $45,000 → $1,125 | B1 p62; NZF |
| T81 (P0) | A38 | Account flagged `impermissible_income` $4,000 + lawful cash $10,000 | $250; the $4,000 is excluded and shown as "to be returned or disposed of" | B2 p27 Q16 |

## 15. MVP priorities and team execution
P0: single policy, anniversary-based assessment (5B), cash, personal exclusions, market-value trading shares, income shares at 0% default, coin-type crypto with local note, user-chosen treatment for ambiguous assets, individual ownership, confirmed due debt, historical FX and gold carry-forward, continuous Hawl, override, explanations, native sync refresh, monthly estimates, preview gating and authorization. P1: provider XAU history, physical gold detail and trade land enhancements. Future: payment tracking, separate lots, historical settings/debts, immutable assessments; endpoint and solar methods documented only. Four owners: calculator/calendar/Hawl; WealthSeries/PriceBook/persistence; UI/onboarding; QA/docs/demo. Freeze contracts first. The original P0 set contains 22 cases, plus six targeted v0.4 regression checks; add smoke coverage for crypto, stale prices, missing prices, imports and pending sync if time permits.

## 16. Revision history and judge documentation

v0.7 closes section 22: an evidence-capture script and register, a scholar letter, the verbatim 2017 Council text on virtual currency, and daily gold prices cross-checked against the World Bank.

v0.6.1 cross-checks the team's asset-rules PDF (أحكام الزكاة لأصول تطبيق Sure): adds `excluded_amount` for interest, A39–A41 (assets held for sale, business inventory, withdrawable retirement net of penalties), splits HSA/second-home/multi-family mappings, documents the three debt-deduction methods, and adds E78–E87 and T82–T84.

v0.6 (final) merges the team's v0.5 (web evidence for PS02, PS03, PS05, PS11, PS13, NZF, IIFA, ZATCA, gold data) with the supplied-book verification (B1/B2 page-cited rules A16–A38, debts 8A, after-due rules 8B, tests T67–T81). It re-verifies the key web sources, corrects the income-share default to 0% (PS11/IIFA 28), adds the Palestinian Council's 2017 position on Bitcoin, verifies the gold series against official World Bank quarterly averages and replaces the unverifiable spot quote, defines anniversary-based assessment (5B), records decisions D1–D8 (section 20) and adds the edge-case index (section 21).

v0.4 restores stable rule IDs and test traceability, defines category and purpose enums, specifies status precedence, incorporates team-reported sync APIs and liability signs, simplifies debt rules, scopes shared gold prices to families, and separates asset-only Hawl detection from assessment-date debt deductions. Historical charts are explicitly Gregorian month-end snapshots.

`docs/zakat.md` outline: What it does; Rules implemented with sources; Assumptions; Not supported or user-chosen; How calculation works (diagram); Data model; How recalculation works; Tests. Update it to actual implemented features and executed results before submission. Keep this master reference as internal appendix.

## 17. Source register and traceability
Newly checked relevant passages (V); links are original source URLs, not a claim of full-text review. English titles translated where needed. Prior sources retained as leads, not promoted automatically.

- PS02 V: Palestinian Dar Al-Ifta, Fatwa 886 (publication date not established), monetary Nisab, cites 20 Feb 2025 decision 1/225: [original](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AA%D9%82%D8%AF%D9%8A%D8%B1+%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%86%D9%82%D9%88%D8%AF). Section 4.
- PS05 V: Fatwa 891, mixed wealth, cites 23 Feb 2012 decision 2/95: [original](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AD%D9%83%D9%85+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D8%A7%D9%84%D9%85%D8%AE%D8%AA%D9%84%D8%B7). Sections 5,8; no explicit dip rule.
- PS06 V: Fatwa 887, trade land, cites 10 May 2018 decision 2/163: [original](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D8%A3%D8%B1%D8%B6+%D8%A7%D9%84%D9%85%D8%B9%D8%AF%D8%A9+%D9%84%D9%84%D8%AA%D8%AC%D8%A7%D8%B1%D8%A9). A04.
- PS11 V: Council decision 1/133, 22 Oct 2015, sections four and five pp1–2 [original](https://www.darifta.ps/majles/show.php?id=240#page=2). A05/A06 and shares Hawl; both pages inspected; see section 19 for scope.
- PS13 V: Dar Al-Ifta collection 6 [p65 gold](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65), [p66 land](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=66), [p67 rental and business](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=67). A02–04,A08–09.
- NZF crypto V, approved 13 Aug 2023 [original](https://nzf.org.uk/knowledge/zakat-on-cryptocurrencies/). A07.
- NZF shares V, approved 8 Aug 2023 [original](https://nzf.org.uk/knowledge/zakat-on-shares/). A06.
- NZF pensions V, approved 8 Aug 2023 [original](https://nzf.org.uk/knowledge/pensions/). A12.
- NZF solar V [original](https://nzf.org.uk/knowledge/can-a-solar-year-be-used-for-zakat-calculation/). Section 6; AAOIFI original not verified.
- IIFA 121 (3/13), 27 Dec 2001 V [original](https://iifa-aifi.org/en/2093.html). A06.
- IIFA 143 (1/16), 14 Apr 2005 V partial [original](https://iifa-aifi.org/en/33562.html). A01,A12,A13.
- IIFA 1 (1/2), 28 Dec 1985 V partial [original](https://iifa-aifi.org/en/32192.html). A14; English second clause truncated.
- IIFA 237 (8/24), Nov 2019 V partial [resolution compilation p640](https://iifa-aifi.org/wp-content/uploads/2024/12/IIFA-Resolutions-2024.pdf#page=640). Context only, not crypto Zakat proof.
- PS07 (889), PS08 (242), PS09 (605), PS10 (430), PS12 (1/231): targeted searches did not retrieve exact rulings; U, not used as supporting evidence. PS11 both pages checked in v0.5. PS04 unpaid salaries not reopened. PS03 annual announcement verified in section 19; not used as historical daily prices. No verified US-specific new ruling. Original AAOIFI standard 35 not obtained.

### Sources added or re-verified in v0.6 (W)

- PS02 Fatwa 886, PS03 2026 announcement, PS05 Fatwa 891, PS06 Fatwa 887, PS11 Council 1/133, PS13 vol 6 pp 65–67: re-opened 4 Dec 2026; content as in 2B.
- IIFA 1 (1/2) debts: <https://iifa-aifi.org/en/32192.html>. IIFA 2 (2/2) leased real estate: <https://iifa-aifi.org/en/32196.html>. IIFA 28 (3/4) shares: <https://iifa-aifi.org/en/33247.html>. IIFA 121 (3/13) income shares: <https://iifa-aifi.org/en/2093.html>.
- NZF shares, pensions, crypto and solar-year pages (URLs in section 17 above); re-opened 4 Dec 2026.
- ZATCA, Zakat guidelines for individuals §3.1.1 and §3.2: <https://www.zatca.gov.sa/en/HelpCenter/guidelines/Documents/Zakat_Individual.pdf>.
- Ibn Baz on salary (pooling as advance payment): <https://binbaz.org.sa/fatwas/5710>, <https://binbaz.org.sa/fatwas/5789>.
- Palestinian Council 2017 position on Bitcoin (secondary report quoting Mufti Muhammad Hussein): <https://bnews.ps/ar/node/17799>; listed by Dorar: <https://dorar.net/feqhia/7353>. The original council text was not located.
- End-of-service benefit (comparative, Egypt's Dar al-Ifta fatwa 24319): <https://www.dar-alifta.org/ar/fatwa/details/24319>.
- World Bank Pink Sheets, Jan 2026 and May 2026 (monthly gold), Dec 2026 (Sep–Nov 2026 and quarterly averages): <https://thedocs.worldbank.org/en/doc/18675f1d1639c7a34d463f59263ba0a2-0050012025/related/CMO-Pink-Sheet-January-2026.pdf>, <https://thedocs.worldbank.org/en/doc/74e8be41ceb20fa0da750cda2f6b9e4e-0050012026/related/CMO-Pink-Sheet-May-2026.pdf>, <https://thedocs.worldbank.org/en/doc/74e8be41ceb20fa0da750cda2f6b9e4e-0050012026/related/CMO-Pink-Sheet-December-2026.pdf>.
- Kitco live gold, 1 Dec 2026 14:03 NY: <https://www.kitco.com/charts/gold>.

### Supplied-file page register (S)

- **B1** (PDF page = printed page): p2 (definition; non-growing personal wealth), p4 (conditions; minors; dip resets hawl), p5 (stable ownership; ownerless funds; mudaraba; hawl exceptions), p6 (lunar year; acquired wealth; salary methods; exchange), p7 (categories; 2.5%), p8 (85 g; karat table), p9–10 (595 g; lower-of-two practice; gold-only view), p11 (joining gold and silver; forbidden vessels), p12 (demonetized money), p13–14 (jewellery), p15–17 (trade goods; shares; rent), p55–60 (intention; promptness; advance payment; arrears; unlawful money; loss after due), p61–63 (receivables; retirement money; debts), p64–65 (rotating group; estate).
- **B2** (printed page = PDF − 3): pp 13–17 (arrears; minors; evasion; advance payment; delay), 20–32 (conditions; nisab/purity; joint wealth; inaccessible wealth; debts; unlawful money; rent; hawl; acquired wealth; dips; exchange), 35–39 (deferred dowry; public funds; rotating group; multiple countries; loss after due), 72–73 (doubtful money), 76–83 (nisab choice; jewellery; white gold; deposits; joining; currencies; jeweller), 84–95 (trade goods; intent; valuation; shares; bonds; sukuk; rental), 137–143 (intention; taxes; overpayment).

### Original research inventory (prior coverage, not newly certified)
| ID | Supplied item | Coverage in this pass |
|---|---|---|
| R0 | Pasted research specification | Reviewed requirements |
| R1 | 01_General_Rules.docx | All paragraphs/tables extracted; secondary summary |
| R2 | 02_Nisab.docx | All paragraphs/tables extracted; secondary summary |
| R3 | 03_Hawl.docx | All paragraphs/tables extracted; secondary summary |
| R4 | 04_Cash_Banking.docx | All paragraphs/tables extracted; secondary summary |
| R5 | 05_Gold_Silver.docx | All paragraphs/tables extracted; secondary summary |
| R6 | 06_Debts_Loans.docx | All paragraphs/tables extracted; secondary summary |
| R7 | 07_Investments_Trade.docx | All paragraphs/tables extracted; secondary summary |
| R8 | 08_Real_Estate.docx | All paragraphs/tables extracted; secondary summary |
| R9 | Sure_Zakat_Research_Sources(3).docx | Register and hyperlinks extracted; not all linked texts reviewed |
| B1 | Abdullah bin Muhammad al-Juhani, Foundations of Jurisprudential Issues — Book of Zakat, 65 pp | All 65 pages OCR'd; zakat al-mal pp 2–17 and 55–65 read in full; figures checked against page images (v0.5) |
| B2 | Explanation of the Book of Zakat, Syrian Higher Hajj Committee religious guidance department, supervised by Imad al-Jilalati, 1444/2023, 147 PDF pp | Printed pp 13–42, 72–95 and 137–143 read in full (v0.5); printed page = PDF page − 3 |

R1–R8 explicitly caution that their references were not rechecked. Treat school tables as secondary, not proof of every intra-school detail. B1 pp 8–10 supports 85/595 weights but selects lower monetary threshold, conflicting with local policy; pp 4–6 discusses continuous nisab and independently acquired wealth; pp 13–14 presents jewellery disagreement. B2 printed pp 31–32 Q26 compares continuous and endpoint hawl; pp 86–89 discusses change of intent and trade valuation. These are material differences, not errors to erase.


### Repaired supplied hyperlink inventory
All 40 malformed terminal encodings removed; syntactic repair does not prove availability. Unlisted verification status = lead only.
1. <https://www.darifta.ps/>
2. <https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=%D8%AA%D9%82%D8%AF%D9%8A%D8%B1+%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%86%D9%82%D9%88%D8%AF>
3. <https://www.darifta.ps/news/shownew.php?title=%EF%BB%BF%D9%85%D9%82%D8%A7%D8%AF%D9%8A%D8%B1+%D8%B5%D8%AF%D9%82%D8%A9+%D8%A7%D9%84%D9%81%D8%B7%D8%B1%D8%8C+%D9%88%D9%81%D8%AF%D9%8A%D8%A9+%D8%A7%D9%84%D8%B5%D9%88%D9%85%D8%8C+%D9%88%D9%86%D8%B5%D8%A7%D8%A8+%D8%B2%D9%83%D8%A7%D8%A9+%D8%A7%D9%84%D9%85%D8%A7%D9%84+%D9%84%D9%87%D8%B0%D8%A7+%D8%A7%D9%84%D8%B9%D8%A7%D9%85+1447%D9%87%D9%80%2F2026%D9%85>
4. <https://www.darifta.ps/majles2014/showfile/show.php?id=472#page=1>
5. <https://nzfworldwide.com/wp-content/uploads/2022/03/NZF_Zakat-Calculation-Principle-No.1.pdf>
6. <https://nzf.org.uk/>
7. <https://nzf.org.uk/knowledge/todays-nisab-rates/>
8. <https://www.islamic-relief.org.uk/giving/islamic-giving/zakat/zakat-rules/>
9. <https://www.islamic-relief.org.uk/giving/islamic-giving/zakat/nisab/>
10. <https://islamic-relief.org/zakat-calculator/>
11. <https://islamic-relief.org/zakat-faq/>
12. <https://islamic-relief.org/zakat-year/>
13. <https://www.zakat.org/>
14. <https://www.zakat.org/resource-center/conditions-and-calculations>
15. <https://iifa-aifi.org/en/resolutions>
16. <https://iifa-aifi.org/en/33247.html>
17. <https://iifa-aifi.org/en/32840.html>
18. <https://iifa-aifi.org/wp-content/uploads/2024/12/IIFA-Resolutions-2024.pdf>
19. <https://aaoifi.com/>
20. <https://zatca.gov.sa/en/MediaCenter/Publications/Documents/Fiqh%20of%20Zakat%20Estimation%20Book-En.pdf>
21. <https://www.lbma.org.uk/prices-and-data/lbma-precious-metal-prices>
22. <https://www.gold.org/goldhub/data/gold-prices>
23. <https://islamic-relief.org/Zakat/nisab/>
24. <https://github.com/we-promise/sure>
25. <https://app.sure.am/>
26. <https://github.com/we-promise/sure/blob/main/app/models/account.rb>
27. <https://github.com/we-promise/sure/blob/main/app/models/concerns/accountable.rb>
28. <https://github.com/we-promise/sure/blob/main/app/models/depository.rb>
29. <https://github.com/we-promise/sure/blob/main/app/models/investment.rb>
30. <https://github.com/we-promise/sure/blob/main/app/models/property.rb>
31. <https://github.com/we-promise/sure/blob/main/app/models/vehicle.rb>
32. <https://github.com/we-promise/sure/blob/main/app/models/other_asset.rb>
33. <https://github.com/we-promise/sure/blob/main/app/models/crypto.rb>
34. <https://github.com/we-promise/sure/blob/main/app/models/balance.rb>
35. <https://github.com/we-promise/sure/blob/main/app/models/exchange_rate.rb>
36. <https://github.com/we-promise/sure/blob/main/app/models/loan.rb>
37. <https://github.com/we-promise/sure/blob/main/app/models/credit_card.rb>
38. <https://github.com/we-promise/sure/blob/main/app/models/current.rb>
39. <https://github.com/we-promise/sure/blob/main/app/models/transaction.rb>
40. <https://github.com/we-promise/sure/blob/main/db/schema.rb>

## 18. Release checklist and limitations
- [ ] Trace native mutation paths and test sync transitions; validate dated FX and metal units/provider availability.
- [ ] Validate tabular calendar independently; review continuous Hawl, pooled cash, debt and extensions with qualified scholar.
- [ ] Execute migrations up/down; run `bin/rails test`, `bin/rubocop`, `bin/brakeman`, `npm run lint` in configured development environment.
- [ ] Obtain real dated demo gold observations; run `rake zakat:demo` twice safely; rehearse and update judge docs.
- [ ] Push branch; submit early; resubmit after every push so the portal captures the latest SHA.
- [ ] Save evidence PDFs listed in section 22; screenshot the dated gold quote used in the demo.

No production code, migrations or tests executed in this revision. Repository facts and line numbers are supplied by the team. Section 19 records newly checked evidence; other verification statuses are inherited and unresolved sources remain leads. Historical classifications and ownership apply retroactively; current confirmed debt is a scenario deduction at snapshot dates only, never in Hawl detection. Stale gold prices may affect threshold crossings. No religious certification. Numerical test examples are synthetic.



## 19. Evidence closure — eleven requested topics (4 December 2026)

This section supersedes conflicting earlier source descriptions. Existing rule IDs and architecture remain stable. The original source pages were inspected through web retrieval; this is not a new scholarly approval. Original Arabic titles are retained only for identification. Source URLs are directly usable. Original PDF/webpage captures were not saved locally because direct network access failed; print the linked pages to PDF with URL headers enabled. Do not claim a saved original exists until it does.

| Request | Evidence status | Rule / decision |
|---|---|---|
| 1 Fatwa 886 | Full webpage retrieved; PDF capture outstanding | NIS-01 |
| 2 2026 announcement | Original retrieved | NIS-01 |
| 3 Gold prices | v0.6: monthly series verified against World Bank Pink Sheets and quarterly averages; spot quote replaced by verified Kitco 1 Dec 2026 | NIS-01, SAFE-05 |
| 4 Crypto | NZF original retrieved; v0.6 adds Palestinian Council 2017 position (secondary report) | A07, D7 |
| 5 Council 1/133 | Both pages retrieved | A05, A06, HWL-02 |
| 6 Fatwa 891 | Full webpage retrieved | DEBT-01 |
| 7 Volume 6 pp65–67 | All three page images inspected | A02–A04, A08–A09 |
| 8 Local dips / salary / gifts | No local ruling; majority view in B1/B2 and Ibn Baz support the method | HWL-01/02 disclosed, source-backed |
| 9 NZF pension and shares | Both original pages retrieved | A06, A11, A12 |
| 10 IIFA 28 | Full original retrieved; follow-up 121 also checked | A05/A06 |
| 11 Silver 595g | Official ZATCA guidance retrieved | A10; alternative threshold only |

### 19.1 PS02 — Fatwa 886
Palestinian Dar Al-Ifta, Mufti Muhammad Ahmad Hussein, *Determining the Nisab of monetary wealth* (تقدير نصاب زكاة النقود). Publication date not stated in the body. [Full original](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=تقدير+نصاب+زكاة+النقود). It rejects silver as the monetary threshold in favor of 85g gold and references Council 1/225 (20 February 2025), which adopted JOD 5,600 for 2025. Implement NIS-01; do not use the cheaper metal for monetary wealth. Preserve original via browser print, including URL. Suggested evidence filename: `PS02_Fatwa_886.pdf`.

### 19.2 PS03 — Official 1447/2026 announcement
Palestinian Higher Fatwa Council, published 23 February 2026. [Original announcement](https://www.darifta.ps/news/shownew.php?title=%EF%BB%BFمقادير+صدقة+الفطر،+وفدية+الصوم،+ونصاب+زكاة+المال+لهذا+العام+1447هـ%2F2026م), final section on monetary Nisab. The council adopted JOD 7,000, using local 24K gold averaging JOD 83/g over the stated Hijri period (85 × 83 = 7,055 before adoption). It allows adjustment with gold prices and specifies lunar months. Display the official announcement separately from the dynamic estimate; never imply the spot USD threshold is the official JOD figure. Suggested capture: `PS03_Nisab_2026.pdf`.

### 19.3 DATA-GOLD: verified dated quote and monthly series (re-verified in v0.6)

**Dated spot quote (W):** Kitco live gold page, 1 December 2026, 14:03 New York time: USD 3,609.30 per troy ounce; USD 116.04 per gram; USD 116,043.47 per kg. Store USD 116.04347 per gram (from the kilogram figure). Nisab = 85 × 116.04347 = USD 9,863.69495 → **USD 9,863.69**.
The team's earlier quote (4 December 2026, 06:44 EST, USD 3,656.50/oz) could not be re-opened and is not used. Take a dated screenshot of whichever quote is used in the demo.

**Monthly series (W, World Bank Pink Sheet "Gold, spot average of daily rates").** The individual monthly values were confirmed from the January 2026, May 2026 and December 2026 Pink Sheets. The remaining months were checked against the official quarterly averages:

- Q4 2025 = 4,152: (4,058 + 4,087 + 4,309) / 3 = 4,151.3 ✓
- Q1 2026 = 4,876: January = 3 × 4,876 − 5,020 − 4,856 = 4,752 (table 4,753; rounding) ✓
- Q2 2026 = 4,512: May + June = 3 × 4,512 − 4,721 = 8,815; table 4,587 + 4,228 = 8,815 ✓
- Q3 2026 = 4,268: July + August = 3 × 4,268 − 4,319 = 8,485; table 4,073 + 4,411 = 8,484 (rounding) ✓

| Observation date | USD/troy oz | USD/g | Verification |
|---|---:|---:|---|
| 2025-10-31 | 4,058 | 130.46773 | Pink Sheet Jan 2026 (W) |
| 2025-11-30 | 4,087 | 131.40010 | Pink Sheet Jan 2026 (W) |
| 2025-12-31 | 4,309 | 138.53757 | Pink Sheet Jan 2026 (W) |
| 2026-01-31 | 4,753 | 152.81250 | Derived from Q1 2026 (W), ±1 rounding |
| 2026-02-28 | 5,020 | 161.39675 | Pink Sheet May 2026 (W) |
| 2026-03-31 | 4,856 | 156.12403 | Pink Sheet May 2026 (W) |
| 2026-04-30 | 4,721 | 151.78367 | Pink Sheet May 2026 (W) |
| 2026-05-31 | 4,587 | 147.47547 | Sum checked against Q2 2026 (W) |
| 2026-06-30 | 4,228 | 135.93336 | Sum checked against Q2 2026 (W) |
| 2026-07-31 | 4,073 | 130.94999 | Sum checked against Q3 2026 (W), ±1 |
| 2026-08-31 | 4,411 | 141.81694 | Sum checked against Q3 2026 (W), ±1 |
| 2026-09-30 | 4,319 | 138.85907 | Pink Sheet Dec 2026 (W) |
| 2026-10-31 | 4,105 | 131.97881 | Pink Sheet Dec 2026 (W) |
| 2026-11-30 | 3,821 | 122.84800 | Pink Sheet Dec 2026 (W) |
| 2026-12-01 | 3,609.30 | 116.04347 | Kitco spot bid (W) |

Conversion: USD/g = USD/oz ÷ 31.1034768 (checked: 4,058 ÷ 31.1034768 = 130.4677).

Usage rules stay as in v0.5: monthly averages are dated at month-end, are never applied before the month ends, and any hawl built on them is labelled "approximate (monthly average prices)". The resulting nisab range over the window is 85 × 116.04 = USD 9,864 (minimum) to 85 × 161.40 = USD 13,719 (maximum).

**Demo fixture:** keep eligible wealth at USD 5,000 (below every threshold) until the crossing date, then at least USD 20,000 (above the USD 13,719 maximum) for more than one lunar year. With USD 20,000 assets and USD 500 confirmed due debt: W = 19,500 → **USD 487.50**.

**Daily series (v0.7, W).** metalcharts.org publishes XAU/USD daily OHLC as CSV (`https://metalcharts.org/data/xauusd-daily-2025.csv` and `…-2026.csv`). The files were fetched on 4 Dec 2026 (≈16:50 UTC) in the built-in browser: 259 rows for 2025, 242 for 2026, last row 2026-12-04 (an intraday bar at fetch time). Cross-check: the monthly mean of the daily closes matches the World Bank monthly average within 0.2% for 13 of the 14 months from Oct 2025 to Nov 2026 (e.g. Nov 2026: 3,820.6 vs 3,821; Mar 2026: 4,856.0 vs 4,856). January 2026 differs by 0.7% (4,719.8 vs 4,753), consistent with different daily reference times during that month's volatility.

| Daily-close statistic (1 Oct 2025 – 4 Dec 2026) | USD/oz | USD/g | 85 g nisab (USD) |
|---|---:|---:|---:|
| Minimum close (2026-11-20) | 3,520.57 | 113.18895 | 9,621.06 |
| Maximum close (2026-03-02) | 5,330.95 | 171.39402 | 14,568.49 |
| Latest close at fetch (2026-12-04, intraday) | 3,741.13 | 120.28012 | 10,223.81 |

**Policy (replaces the monthly-average rule for the demo and for P1):**
- `zakat_metal_prices` is seeded from the daily CSV (date = trading date, price = close ÷ 31.1034768, source = "metalcharts.org XAU/USD daily close", currency USD).
- Weekends and holidays carry forward the previous close (same LOCF as Sure's FX importer).
- With daily data the hawl is no longer labelled "approximate".
- The monthly World Bank series stays as the cross-check and fallback.
- Demo fixture unchanged: USD 5,000 before the crossing, then ≥ USD 20,000 (above the USD 14,568 maximum daily nisab) for more than one lunar year.
- Provide `rake zakat:import_gold_prices[path_to_csv]` so the team can refresh the data without code changes.

### 19.4 NZF crypto — A07
[Zakat on cryptocurrencies](https://nzf.org.uk/knowledge/zakat-on-cryptocurrencies/), approved by Mufti Amjad, 13 August 2023. Currency-like coins and assets acquired for resale are eligible at anniversary market value; other tokens depend on their rights. Default inclusion is a suggestion for ordinary currency-like crypto, not blanket treatment of all tokens. Confirm unusual tokens, ownership and market valuation. No Palestinian crypto ruling was located. Do not separately count holdings already in account balances.

**Local position (v0.7, W):** the Palestinian Higher Fatwa Council (2017) prohibits dealing in virtual currency "as long as its reality is as described" ("ما دام واقعها كما وصف"), because of gross gharar and gambling. It also may not be bought or sold, being of unknown issuer, unguaranteed and highly volatile. The text is quoted verbatim by Jordan's General Iftaa' Department (aliftaa.jo, Research 231) and by Ramallah News; it is reported by al-Iqtisadi, al-Hayat al-Jadida and bnews.ps. The ruling is conditional on the asset's reality and says nothing about zakat on holdings already owned; this question is item 4 of the scholar letter (`docs/zakat/evidence/scholar_questions_ar.md`). Policy D7: the app does not endorse holding crypto; if the user holds coin-type crypto it is included at market value with this note, because prohibition of a transaction does not remove ownership (analogy with bonds, B2 p93, labelled as an analogy).

### 19.5 PS11 — Council 1/133, shares
[Original two-page decision](https://www.darifta.ps/majles/show.php?id=240), 22 October 2015, sections four and five. Page 1 distinguishes trading from income-oriented ownership and favors excluding fixed productive assets in the latter case, with eligible profits assessed subject to conditions. Page 2 describes market valuation and joining shares to an existing wealth Hawl. Read the two pages together; do not apply page 2 as an unconditional rule for every long-term share. Trading: full market value. Income-oriented: ask the user to identify treatment; fixed productive assets are not automatically included, retained dividends are counted in cash only once. Mixed/unknown portfolios require confirmation or a sourced user fraction. The international underlying-assets method is a separately labeled alternative. Company-paid Zakat adjustment is not automated. Regression: a $20k income portfolio must not silently become $500 due; a confirmed 30% fraction contributes $150 assuming other conditions.

**v0.6 re-check (W):** the council states two views for income-held shares in fixed-asset companies and adopts as stronger the view that zakat is not due on the shares themselves but on their profits, once the profits reach nisab and a year passes. Page 2's market valuation applies to trading shares. Therefore the **default for income shares is 0% of share value** (dividends are already in cash), as in IIFA 28 (Third) and B2 p92 (S). IIFA 121 and the NZF proxy remain labelled alternatives (D6).

### 19.6 PS05 — Fatwa 891
[Original mixed-wealth fatwa](https://www.darifta.ps/fatawa/showfatwa.php?subfatwa=حكم+زكاة+المال+المختلط), Mufti Muhammad Ahmad Hussein, publication date not stated; cites Council 2/95 of 23 February 2012. It assesses wealth at completion of the lunar year and says future financial obligations do not prevent Zakat when wealth exceeds essential needs and currently due debts. Deduct confirmed eligible unpaid due debt only. A scheduled future payment is not automatically due; loan and card suggestions require confirmation. The source does not establish an asset-only historical Hawl algorithm; that remains an engineering assumption.

### 19.7 PS13 — Palestinian fatwa collection, volume 6 (2022)
[Original PDF](https://darifta.ps/press/fatawa6/fatawa6.pdf#page=65), printed pp65–67 (PDF pages 65–67). All three page images checked.
- p65: savings/trade gold eligible; customary jewellery excluded under preferred majority view, unlike Hanafi view. Savings gold can join other wealth.
- p66: savings/trade land valued annually; personal dwelling excluded; resale property valued at market price.
- p67: rental principal excluded; rent assessed subject to Nisab and Hawl; business inventory rather than fixed production assets included. Retained rent already in cash must not be added twice.
These support A02–A04 and A08–A09. Current intent applied retrospectively is an MVP limitation, not a ruling about changed intent.

### 19.8 Local Hawl dips and acquired income — unresolved
Targeted searches for نقص النصاب أثناء الحول, زكاة الراتب, and related terms did not retrieve a directly applicable Palestinian ruling. PS05 establishes the lunar-year and closing-wealth conditions, not whether temporary dips reset Hawl. PS11 supports pooling shares, not a blanket rule for salary and gifts. Keep continuous Hawl and pooled cash as explicitly disclosed project choices, not locally verified fatwas. They are, however, the majority view in the supplied books (B1 p4, p6, p56; B2 p30–32, p31 Q25), and pooled salary is Ibn Baz's stated method (binbaz.org.sa 5710, 5789); cite these in the docs. Do not infer a ruling from search absence. Ask Dar Al-Ifta to confirm both questions and the interaction of due debt with continuous Hawl. Until then, show a methodology note and allow reasoned start-date override. Separate lots and endpoint approach remain future work.

### 19.9 NZF pension and shares
[NZF shares](https://nzf.org.uk/knowledge/zakat-on-shares/) and [NZF pensions](https://nzf.org.uk/knowledge/pensions/), both approved by Mufti Amjad on 8 August 2023. Shares: resale at market value; income/mixed portfolios use underlying eligible assets, with a 25% proxy based on FTSE 100 analysis. Pensions: defined-benefit schemes excluded under NZF; defined-contribution schemes assessed on underlying eligible assets. Published pension proxies: Shariah funds 26%, direct property 15%, equity 27%, mixed 50%, fixed-interest capital 100% (impermissible returns separate). The same pension page also offers a 25% equity rule of thumb; do not treat 25% and 27% as identical. Offer user-confirmed fractions, not automatic UK-specific rules for every local or US pension. $10k × 25% × 2.5% = $62.50 contribution if conditions hold.

### 19.10 IIFA 28 and 121
[Resolution 28 (3/4)](https://iifa-aifi.org/en/33247.html), 11 February 1988, original full English text, clauses 1–4. Shareholder responsibility, authorized company payment, attributable company Zakat, trading market value, and conditional dividend treatment are distinguished. [Resolution 121 (3/13)](https://iifa-aifi.org/en/2093.html), 27 December 2001, clarifies that income-share owners should investigate and estimate underlying eligible assets where present; income-only treatment applies where the company has no eligible assets. Neither establishes the NZF 25% proxy. B2 p92 was compared in v0.6 and agrees with Resolution 28 (S). Avoid double counting company-paid amounts or dividends already in cash; unresolved company-paid cases require user confirmation.

### 19.11 Silver — ZATCA
[Zakat guidelines for individuals, p17](https://www.zatca.gov.sa/en/HelpCenter/guidelines/Documents/Zakat_Individual.pdf#page=17), Saudi Zakat, Tax and Customs Authority, section 3.2. The guidance identifies 200 Islamic dirhams with 595g pure silver and 20 mithqals with 85g pure gold. 600g is a possible rounded approximation, not established as the origin of every 600g convention. Other weight conventions exist. The Saudi guidance uses the lower monetary threshold, unlike PS02; do not import that rule into ps_local_v1. Silver asset treatment remains user-confirmed; no separate silver-based monetary Nisab in MVP.

### 19.12 Release evidence checklist
- [ ] Save original PS02 and PS03 pages as PDF with URL headers; save PS11 and PS13 original PDFs or relevant page captures.
- [ ] Capture a dated market quote; verify the monthly series against the original workbook or replace with daily data; label approximate historical Hawl.
- [ ] Save NZF and IIFA original pages as evidence; retain original URLs.
- [ ] Obtain scholarly clarification for local temporary dips, salary/gifts, and asset-only Hawl; do not claim resolution prematurely.
- [ ] Confirm income-share purpose before full-market inclusion; add regression tests for unknown purpose, income fraction and company-paid uncertainty.
- [ ] Update judge-facing docs to actual implemented behavior and executed tests.

No repository code, migrations, or runtime tests were changed or executed in v0.5. This document is the revised research and engineering baseline, not a religious certification.

## 20. Decisions adopted for v0.6 (team may override; change the policy version if you do)

| ID | Question | Adopted answer | Basis |
|---|---|---|---|
| D1 | Debt conditions from B1 p63 / B2 p138 (no surplus non-zakatable assets that could pay it; not borrowed for luxuries or trade) | **Shown as an information checklist** next to the due-amount field; not applied automatically | PS05 states only the due/non-due distinction; the extra conditions are a school-level refinement |
| D2 | Subtract last year's unpaid zakat as a debt (Hanafi, B2 p26 Q14) | **No.** Past anniversaries are listed separately (PAY-01) | No local ruling; avoids hidden compounding |
| D3 | Retirement accounts default | **Suggest 0%** when the user confirms the money cannot be withdrawn (B1 p62); otherwise the user enters a fraction, with the NZF proxies (26/15/27/50/100%) offered as labelled options | B1 p62; NZF pensions (W) |
| D4 | Receivables not yet due | **No preselected value**; help text shows the positions in 8A | B1 p61 vs majority |
| D5 | Customary jewellery note | **Show** a one-line note: "Some scholars (Hanafi) require zakat on worn jewellery; paying it is the cautious option (B2 p77)." | B2 p77 |
| D6 | Income-held shares default | **0% of the share value**; dividends are already counted in cash. The IIFA 121 underlying-assets method and the NZF 25% proxy are optional user fractions. | PS11, IIFA 28, B2 p92 |
| D7 | Crypto default | **Coin-type crypto: include at market value**, with a visible note: "The Palestinian Higher Fatwa Council (2017) did not permit trading Bitcoin; if you hold it, NZF (2023) treats it as zakatable. Prohibition of a transaction does not remove ownership (compare bonds, B2 p93)." Other tokens: ask the user. | NZF (W); bnews.ps report (W); B2 p93 (S, by analogy, labelled as analogy) |
| D8 | Assessment date semantics | Section 5B | PS05 |

## 21. Edge-case index (single checklist for developers, QA and judges)

Each row: the situation, what the app does, the rule, and the test that proves it. "Docs" means the case is explained in the docs and the UI note but needs no code.

| # | Edge case | App behaviour | Rule | Test |
|---|---|---|---|---|
| E01 | Wealth exactly equal to nisab | Qualifies | NIS-02 | T03 |
| E02 | One cent below nisab | BELOW_NISAB, 0 | NIS-02 | T04 |
| E03 | Nisab is not subtracted from the base | 2.5% of whole base | NIS-02 | T05 |
| E04 | Gold weight near the threshold in 21K | Exact decimals (97.14 g 21K < 85 g fine) | NIS-01 A08 | T67 |
| E05 | No gold price on or before a date | INCOMPLETE_DATA | NIS-01 | T62 |
| E06 | Gold price older than 31 days | Calculate, with stale warning | NIS-01 | T62 |
| E07 | Future price for a past date | Never used | SAFE-05 | T32 |
| E08 | Official JOD 7,000 vs live estimate | Both shown, clearly labelled; calculation uses the dated price | NIS-01 | Docs |
| E09 | First day of history already above nisab | ESTIMATE_ONLY until the user attests the start | HWL-01 | T06, T34 |
| E10 | Dip below nisab mid-year | Hawl resets | HWL-01 | T36, T70 |
| E11 | Balance falls to zero | Hawl resets (all schools) | HWL-01 | T37 |
| E12 | Today's debt would push A below N historically | No reset: detection uses assets only | HWL-01 | T61 |
| E13 | Salary or gift received shortly before the anniversary | Pooled; explanation shows the advance-payment part | HWL-02 PAY-02 | T74 |
| E14 | Transfer between own accounts | Counted once; no new hawl | HWL-02 | T09 |
| E15 | Money converted to another currency | Hawl continues | HWL-02 FX-01 | T68 |
| E16 | Cash moved into trading shares | Hawl continues | HWL-02 A24 | T69 |
| E17 | Cash spent on a car or house | Leaves the base; may reset the hawl | A02 HWL-01 | T70 |
| E18 | Second and later anniversaries | Each anniversary assessed on its own date | 5B | T33 |
| E19 | Hijri month 12 day 30 in a common year | Clamp to day 29, disclosed | HWL-03 | T39 |
| E20 | Family time zone around midnight | Family-local date | HWL-03 | T58 |
| E21 | User override of the hawl start | Accepted with a reason unless an observed dip contradicts it | HWL-01 | T56, T66 |
| E22 | Large outflow just before the anniversary | Balances used; neutral note only | 5A | T77 |
| E23 | Personal home, car, furniture | Excluded | A02 | T11 |
| E24 | Rental property | Asset excluded; rent counted in cash once | A03 | T14 |
| E25 | Land or apartment held for sale | Market value at the anniversary | A04 | T15 |
| E26 | Trading shares | Market value | A05/A24 | T16 |
| E27 | Income-held shares | 0% default; optional user fraction | D6 A06 | T42 |
| E28 | Company already paid zakat on shares | User confirms; never auto-subtracted | A24 | Docs |
| E29 | Shares sold mid-year | Proceeds are cash; counted once | A24 | T09 pattern |
| E30 | Funds/ETFs with an unknown mix | User fraction (NZF proxies offered) | A11 | T43 |
| E31 | Coin-type crypto | Included with local-position note | D7 A07 | T41 |
| E32 | Other tokens (utility, staking, locked) | Ask the user; incomplete until answered | A07 | T17 |
| E33 | Savings or investment gold | Included (native value or fine weight) | A08 | T13 |
| E34 | Customary worn jewellery | Excluded, with D5 note | A09 | T12 |
| E35 | Jewellery rented out or kept to sell for expenses | Included | A16 | T72 |
| E36 | Forbidden gold items | Included by weight | A17 | Docs |
| E37 | White gold | Same as gold | A18 | Docs |
| E38 | Gemstones | Excluded unless held for trade | A19 | Docs |
| E39 | Silver | User fraction; aggregated under the gold nisab | A10 | T46 |
| E40 | Islamic-bank profit | Follows the principal's hawl | A20 | T73 |
| E41 | Conventional interest | Excluded; "dispose of, not zakat" warning | A21 | T71 |
| E42 | Interest-bearing bonds and certificates | Principal included; interest excluded | A22 | Docs |
| E43 | Sukuk | Value included | A23 | Docs |
| E44 | Pension that cannot be withdrawn | 0% suggested | A28 D3 | T78 |
| E45 | Defined-contribution pension | User fraction (NZF proxies) | A12 | T44 |
| E46 | Restricted deposit owned by the user | Include if the user confirms ownership | A13 | T45 |
| E47 | Account owned by a child (UGMA/UTMA) | Ownership 0% | A26 | T75 |
| E48 | Fund held for others or with no owner | Excluded | A25 | T76 |
| E49 | Joint account | User's share only (majority) | A37 OWN | T18 |
| E50 | Account visible to the user but not theirs | 0% ownership; never inferred | SAFE-01 | T48 |
| E51 | Another user's private account | Never read, even in totals | SAFE-01 | T29 |
| E52 | Unlawful income | Excluded; disposal note | A38 | T81 |
| E53 | Lost or confiscated money | User fraction, 0% suggested; reminder on recovery | A27 | Docs |
| E54 | Receivable from a solvent debtor | Include (user choice) | A14 8A | T20 |
| E55 | Receivable not yet due or doubtful | User choice; no default | A14 D4 | T20 |
| E56 | Deferred dowry payable only on death/divorce | Not zakatable until received | A31 | Docs |
| E57 | Rotating savings group | Unsupported; user fraction; both views shown | A34 | Docs |
| E58 | Mortgage or long-term loan | Only the confirmed currently due amount deducted | DEBT-01 | T19 |
| E59 | Scheduled payment already paid | Not deducted | DEBT-01 | T47 |
| E60 | Due amount left blank | INCOMPLETE_DATA; explicit 0 allowed | DEBT-01 | T59 |
| E61 | Overdraft (negative cash) | Counted once as a debt | DEBT-01 | Docs |
| E62 | Debt conditions (surplus assets, luxury borrowing) | Checklist only | D1 | T80 |
| E63 | Missing exchange rate | INCOMPLETE_DATA, never 1 | FX-01 | T22, T53 |
| E64 | Multiple currencies | Converted at dated rates to the profile currency | FX-01 | T22 |
| E65 | Sync running | PENDING_DATA | SAFE-03 | T52, T64 |
| E66 | Sync failed | INCOMPLETE_DATA with banner | SAFE-03 | T52, T64 |
| E67 | Backdated add, edit or delete | Re-materialised balances; all later results change | SAFE-04 | T24–T26 |
| E68 | Import of old transactions | Same as E67 | SAFE-04 | T27 |
| E69 | Backdated change moves the nisab crossing | Hawl and anniversaries recomputed | SAFE-04 | T54 |
| E70 | Account deleted | Its history disappears; results say so | SAFE-04 | T60 |
| E71 | Classification changed today | Applied to all dates; disclosed as a scenario | SAFE-04 | T51 |
| E72 | Investment account with holdings | Account end_balance only; holdings never added | SAFE-02 | T55 |
| E73 | Monthly snapshots | Never summed; Gregorian month-ends | SAFE-04 | T31 |
| E74 | Negative or invalid fractions | Rejected | SAFE-05 | T23, T63 |
| E75 | Tax payments | Never treated as zakat | PAY-04 | T79 |
| E76 | Past anniversaries unpaid | Listed; payment never inferred | PAY-01 | Docs |
| E77 | Minors, other zakat types, payment to recipients | Out of scope (not exempt) | §1 | Docs |
| E78 | Interest amount inside an account balance | User enters `excluded_amount`; base = balance − excluded | A21 | T71 |
| E79 | Car or property held for sale | Category `trade`, market value | A39 | T82 |
| E80 | Business inventory | `OtherAsset` account, category `trade` | A40 | T83 |
| E81 | Retirement withdrawable with penalty/tax | Net fraction entered by user | A41 | T84 |
| E82 | Second home / multi-family home | No default; user chooses use, rental or trade | A02–A04 | T63 |
| E83 | Health savings account (HSA) | User fraction (restricted) | A13 | T45 |
| E84 | Each jewellery piece with a different purpose | One `OtherAsset` (or gold) account per piece or group, each with its own purpose | A09, A16 | T72 |
| E85 | Agricultural land produce | Crop zakat (5%/10%) is out of scope; the land itself follows A04 | §1, A04 | Docs |
| E86 | Recording a zakat payment against a real transaction (e.g. "Gifts & Donations" category) | Future (payments, PAY-03/05/06); the app never marks paid automatically | PAY | Docs |
| E87 | Debt "next 12 months" method | Not offered (contradicts PS05); documented | DEBT-01 | Docs |

## 22. Closure of open items (v0.7)

| # | Item | Status | Where |
|---|---|---|---|
| 1 | Evidence files | **Ready to run.** `save_evidence.ps1` saves all 28 sources: web pages printed to PDF by Edge, PDFs and CSVs downloaded. It writes `MANIFEST.csv` with the capture time and SHA-256 of each file. `EVIDENCE_REGISTER.md` states what each source establishes and how it was checked. | `docs/zakat/evidence/` |
| 2 | Scholarly confirmation | **Letter prepared** (Arabic, 5 questions: dips during the year, pooling salary/gifts, due-debt timing and conditions, crypto held despite the 2017 ruling, retirement funds). Cannot be answered before submission; the UI and docs keep these points labelled. | `docs/zakat/evidence/scholar_questions_ar.md` |
| 3 | Original 2017 Bitcoin ruling | **Closed:** verbatim text found, quoted by an official iftaa' body (Jordan's General Iftaa' Department) and by Ramallah News; see 19.4 | 2B, 19.4 |
| 4 | Daily gold history | **Closed:** daily XAU/USD closes, 1 Jan 2025 – 4 Dec 2026, cross-checked against the World Bank (within 0.2% for 13 of 14 months) | 19.3 |
| 5 | Decisions D1–D8 | **Adopted** as recommended (section 20); change `policy_version` if the team overrides any | §20 |

Remaining after v0.7: the team runs `save_evidence.ps1` once (≈3 minutes) and checks that every MANIFEST row says `ok`, and the scholar letter is sent if desired. Nothing else is outstanding for the reference. This reference is the research and engineering baseline, not a fatwa. No code, migrations or tests have been executed yet.
