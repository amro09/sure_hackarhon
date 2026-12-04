# Zakat policy gaps — unresolved decisions

**4 December 2026.** Ordered by priority.
- **P0** blocks a selectable policy or changes common results.
- **P1** affects specific asset types.
- **P2** is advanced.

"Blocks" says what the engine does today: it never guesses.

| ID | Pri | What is missing | Rule / policies | Affects | Evidence or data needed | Engine behaviour now |
|---|---|---|---|---|---|---|
| GAP-01 | P0 | Fiat nisab benchmark for the four schools (no classical text) | N1 / Han, Mal, Sha, Hnb | amount, obligation | Scholar's choice per school, or keep the user choice with gold_85 / lower_of_two | REQUIRES_USER_CONFIRMATION until chosen |
| GAP-02 | P0 | Maliki surplus-asset offset (which non-zakatable assets count as surplus; order) | D1, D3 / Mal | amount, obligation | Original Maliki text (e.g. al-Dasuqi, al-Muntaqa 2/117) and a definition of "surplus" vs basic needs | Bracket → REQUIRES_EXPERT_REVIEW |
| GAP-03 | P0 | Does debt prevent the *start* of the hawl, or only the obligation at year end? | H2 / Han, Mal, Hnb | due date, obligation | Explicit school text on الدين ومنع انعقاد الحول | Bracket (ALG-HAWL-03) |
| GAP-04 | P0 | Hanbali deferred debt: is it fully deducted? (B2 says مطلقا; originals not reopened) | D1, D2 / Hnb | amount | كشاف القناع / الإنصاف passage | EXECUTABLE_WITH_CONFIRMATION + note |
| GAP-05 | P0 | Jewellery beyond custom: excess only or the whole item; how "custom" is measured | J2 / Mal, Sha, Hnb (ps uses user-quantified excess) | amount | School text; Palestinian clarification for ps | Bracket → RER |
| GAP-06 | P0 | Combining method by value vs by parts (Hanafi attribution; Maliki and Hanbali method) | N4 / Han, Mal, Hnb | obligation in metals-only portfolios | Original passages (B2 p31 gives only "combine") | Parts check → RER when they disagree |
| GAP-07 | P1 | Per-lot due dates after the pool anniversary (each acquisition due on its own anniversary) | H3, H5 / Mal, Sha, Hnb | due date | Engineering only | MVP assesses at the pool anniversary only |
| GAP-08 | P1 | Spending order of acquisition lots (FIFO, LIFO, proportional) | LOT-001 / Mal, Sha, Hnb | amount due now vs later | Not a fiqh rule; needs a scholar-approved convention, or a user choice | Bracket FIFO/LIFO → RER when different |
| GAP-09 | P1 | Trade goods in the same pool as cash under the Maliki/Shafi'i end-of-year rule | H2 (H6-010) / Mal, Sha | obligation | School text on mixed pools; a second scan variant | Specified (ALG-HAWL-01 note); not in the golden set |
| GAP-10 | P1 | Fiat pool assignment for Shafi'i (joins gold? silver? its own?) | N4-021 / Sha | amount | Contemporary Shafi'i fatwa | Bracket → RER (G30) |
| GAP-11 | P1 | Prior unpaid zakat: Hanbali two opinions; Maliki original | D4 / Hnb, Mal | amount | Relied-upon Hanbali view | Bracket → RER (G14) |
| GAP-12 | P1 | Doubtful receivable recovered: years, nisab per year | R1 / all | amount, due date | School texts + past-year nisab history | UNDETERMINED (G16) |
| GAP-13 | P1 | Dividends and rent as acquisitions vs growth (Mal, Sha, Hnb) | H4-002 | due date | School texts on غلة / ربح | SCHOLARLY_INFERENCE (lot) + RER flag |
| GAP-14 | P1 | Unpaid wages, deferred dowry as receivables per school | R2 / Mal, Sha, Hnb | amount | Part B R2 NOT_FOUND | Not supported |
| GAP-15 | P1 | Interest component of card and loan balances | D2 / Han, Hnb | amount | User input, or a provider split | REQUIRES_USER_CONFIRMATION |
| GAP-16 | P1 | Funds, ETFs, REITs, sukuk look-through | S2 / all | amount | Holdings composition data (not in Sure) | User fraction required |
| GAP-17 | P1 | Income shares, IIFA 121 look-through | S1 / schools | amount | Company balance sheets | Module unsupported |
| GAP-18 | P2 | Stablecoins, staking rewards, locked tokens | C1 / all | amount, classification | Institutional rulings | UNSUPPORTED_ASSET → INCOMPLETE with bounds |
| GAP-19 | P2 | Multi-year outstanding zakat and payment tracking | D4, PAY / all | amount | New payment ledger (NEW tracking) | Not modelled |
| GAP-20 | P2 | Hanafi/Maliki debased-coin rules | N3 / Han, Mal | amount (rare) | — | UNSUPPORTED |
| GAP-21 | P2 | Solar-year module (2.577%) and the NZF silver module | H6, N1, N2 | amount, date | Original AAOIFI text (only a transcription read) | UNSUPPORTED modules |
| GAP-22 | P2 | Anti-evasion (reducing wealth before the anniversary): Maliki/Hanbali vs Hanafi/Shafi'i | H2 / all | obligation | Intent is not observable | Neutral note only (v0.7 §5A) |
| GAP-23 | P0 (ps, wording) | v0.7 citation fixes: D1 "B2 p138" → B1 p63; §5A advance wording | D1, H3 / ps | explanation only | — | Apply in docs |

## Resolved for `ps_local_v1` by the scholar answers of 4 December 2026 (`PS-ANS`)
- Hawl dips on total wealth (answer 1).
- Combining all monetary assets (answer 2).
- Pensions (answer 4).
- Receivables: strong / doubtful / dead (answer 5).
- Instalment vs due debts, deducted at zakat time (answer 6).

Partly resolved:
- Pooled date as advance payment "when a need calls for it" (answer 3). Follow-up: does the convenience of one date count as a need?

Still open:
- Crypto (question 4).
- The surplus-asset condition for debts.

**Nothing in this list changes a `ps_local_v1` number.** GAP-23 changes wording only, and GAP-05 / GAP-15 / GAP-16 are already handled in ps_local_v1 by user input.
