# Zakat — Remaining Blockers and Open Questions

Date: 2026-12-05. Nothing below was decided in this round. None of it is presented as resolved.

## 1. Religious questions (REQUIRES_EXPERT_REVIEW; left unresolved as instructed)

| ID | Question | State in the app |
|---|---|---|
| C-06 | Nisab basis: the member's chosen basis, or the policy benchmark (`lower_of_two`)? | The app uses the member's choice. With real prices the gold Nisab is 11× the silver one, so this decides most borderline cases (`ZAKAT_REAL_PRICE_IMPACT_REPORT.md` §5). Expected differential difference: APP-SILVER |
| C-07 / GAP-10 | Shafi'i: how fiat money is pooled with one metal | The oracle brackets it; ALG line 101 is narrower |
| C-10 | Maliki: set debt first against surplus non-Zakatable property? | Full deduction; the surplus offset is shown as a note only. The question was asked and **not answered**. Expected differential difference: APP-G12-maliki |
| C-16 | Does a single pooled salary date count as a "need" that permits advance payment? | Not established |
| C-22 | Crypto assets | **Not answered**; the 1 mathematical case is blocked |
| C-23 | The scholar's identity (name, position, channel) for `scholar-answers-2026-12-04.md` | **Not recorded**; not invented here |
| C-26 (new) | A debt figure is missing, but the assets alone are below Nisab: below Nisab, or ask the user? | App: BELOW_NISAB. Oracle: ask. See `ZAKAT_COMBINATORIAL_ADJUDICATION.md` §3 |
| Q-NISAB-ANNOUNCED (new) | Should an announced Nisab (Dar al-Ifta 7,000 JOD for 1447) override the computed one, or be shown beside it? | Not implemented. The figure matches gold at about 83 JOD/g; the spot Nisab on the announcement date was about 9,845 JOD |
| Q-PRICE-BASIS (new) | Which price defines the Nisab: spot or futures, and at what time of day (LBMA PM, close, morning)? | Not specified in the rulebook. The sources differ by 3.4% on 2026-12-04, and by more than 10% on volatile days |

## 2. Data and integration blockers

| ID | Blocker | Unblocks with |
|---|---|---|
| BANK-01 | No bank or aggregator sandbox credential. 0 real and 0 sandbox requests. No provider in the code covers Palestine or Jordan | The owner creates a sandbox key (e.g. Plaid Sandbox) in `.env.local`, then runs `ZAKAT_BANK_INTEGRATION_TEST_RESULTS.md` §3 |
| MD-01 | No licensed spot benchmark (LBMA 403; Twelve Data needs a key). The metals history is a COMEX futures proxy; Frankfurter v2 is a keyless alternative with a timing lag | An LBMA licence or a Twelve Data key, plus a decision on Q-PRICE-BASIS |
| MD-02 | The JOD peg is taken from Bank of Israel cross rates, not from a Central Bank of Jordan publication | A CBJ data source |
| H-05 | The app-wide rate importer carries the last observation forward with no age limit, which defeats the 7-day staleness rule for provider-synced rows | An owner decision on a schema change (`observed_on` or `carried` flag) or a separate observations table (`ZAKAT_HISTORICAL_PRICE_VALIDATION.md` §4) |
| DAR-01 | The Dar al-Ifta 7,000 JOD figure is verified only from two secondary news reports. Maan answered 403; darifta.ps has no copy of the announcement | The primary announcement |

## 3. Application limitations (known, not defects of this round's fixes)

| ID | Item |
|---|---|
| APP-SEP | A manually entered gift cannot be linked to the spending recorded in an account. The app reports 150 where the oracle gives the range 150–225 (3 differential cases) |
| UI-02 | The Hawl chart's copy still says "today's … Nisab", though the series uses each week's own Nisab |
| UI-03 | A possible N+1 query on `zakat_calculations` from `HawlTracker#last_calculation` on the dashboard |
| TEST-01 | The scenario tests are pinned to 2026-12-04 with `travel_to`. Fixture ERB dates (`2.days.ago`) still follow the real clock, so new tests must freeze time too |
