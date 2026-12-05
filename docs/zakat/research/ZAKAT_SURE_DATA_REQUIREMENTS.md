# Zakat engine: what Sure already holds and what it does not

**4 December 2026.** This is a feasibility analysis only; no repository change is proposed here. It was checked against the Sure repository at commit `fc05655` (`db/schema.rb`, `app/models/*`). File and line references are given so they can be re-checked.

Classification codes:
- **AV**: AVAILABLE_IN_SURE.
- **DV**: DERIVABLE_FROM_SURE.
- **UI**: REQUIRES_USER_INPUT.
- **EXT**: REQUIRES_EXTERNAL_DATA.
- **NEW**: REQUIRES_NEW_HISTORICAL_TRACKING.
- **NR**: NOT_RECONSTRUCTABLE.

## 1. What exists

| Sure data | Where | Content relevant to zakat |
|---|---|---|
| Accounts and types | `accounts` + accountables (Depository, Investment, Crypto, Property, Vehicle, OtherAsset, Loan, CreditCard, OtherLiability) | Classification *suggestion* only (v0.7 §7A maps all subtypes) |
| Access | `Account.accessible_by(user)` (account.rb:121); `account_shares` (permission, `include_in_finances`) | Who may *see* an account. No ownership fraction. |
| Daily balances | `balances` (schema 251–275): `date`, `currency`, `end_balance` (virtual), `end_cash_balance`, `end_non_cash_balance`, `cash_inflows`, `cash_outflows`, `net_market_flows` | One row per account per day from the first entry (`Balance::ForwardCalculator`). Liabilities are positive amounts. |
| Entries | `entries` (697–): `date`, `amount`, `currency`, `excluded`, `entryable_type` | Every dated movement, including backdated ones |
| Transactions | `transactions` (2910–): `kind` (`standard`, `funds_movement`, `cc_payment`, `loan_payment`, `investment_contribution`…), `category_id`, `investment_activity_label` (`Dividend`, `Interest`, `Exchange`, `Transfer`…; transaction.rb:216) | Separates transfers from external inflows; labels dividends and interest |
| Transfers | `transfers` (2932–): inflow and outflow transaction pair | Internal movements to exclude from acquisition lots |
| Holdings and trades | `holdings` (1207–): per date `qty`, `price`, `amount`, `security_id`; `trades` (2855–): `qty`, `price`, `lot_source_entry_id` | Market value of each security per day; buy/sell history |
| Securities | `securities` (2367–): `asset_class`, `kind` | Hint only; it does not say trading vs income intent |
| FX | `exchange_rates` (823–): `from`, `to`, `date`, `rate`; importer fills gaps by carrying the last rate forward (`ExchangeRate::Importer` 56–75) | Dated conversion; carried-forward rates must be disclosed |
| Loans | `loans` (1612–): `interest_rate`, `term_months`, `start_date`, `initial_balance`; `Loan#amortization_schedule` (406), `#payment_breakdown(as_of:)` (562) | Principal/interest split **only** when the rate and term are set |
| Credit cards | `credit_cards` (558–): `minimum_payment`, `due_day`, `statement_close_day`, `apr` | No stored statement balance and no "currently due" amount |
| Sync state | `Syncable#syncing?` (:9), `#sync_error` (:94) | PENDING / failure states |
| Family time zone | `families.timezone` | Defines "today" and the dates of daily values |

Not in Sure: gold or silver prices per gram (XAU/XAG exist in `config/currencies.yml` but historical rates are unverified), gold weight and karat, zakat payments, beneficial ownership, debt purpose, and the intent behind a holding.

## 2. Requirement-by-requirement mapping

| Requirement (rule) | Class | How | Limitation |
|---|---|---|---|
| Daily cash value A(d) (H1, H2) | **DV** | `balances.end_balance` × ownership × FX(d) | Starts at the account's first entry; earlier days are unknown, not zero (DATA-001) |
| Coverage start | **DV** | min(`balances.date`) per included account | Account creation date is not proof of acquisition |
| Investment value per day (S1) | **DV** | `holdings.amount` by date, or `end_non_cash_balance` | Provider price gaps are carried forward (`security_prices.carried_forward`) |
| Trading vs income intent (S1) | **UI** | per-account (or per-holding, P1) setting | Not inferable from `asset_class` |
| Gold weight and karat (N3, J1–J3) | **UI** | `zakat_account_settings.gold_weight`, `gold_karat` | Sure stores only a money value for OtherAsset |
| Jewellery purpose and beyond-custom weight (J1, J2) | **UI** | purpose enum; `excluded_amount` or a new weight field | Intent cannot be derived |
| Metal price per fine gram (N1, N2) | **EXT** | `zakat_metal_prices` (dated, sourced); CSV import of XAU daily closes (v0.7 §19.3) | Silver series needed only for `lower_of_two` |
| FX on the date (FX-001) | **AV** | `exchange_rates`; `Money#exchange_to(currency, date:)` (lib/money.rb:91) | Missing rate → INCOMPLETE (no substitution with 1) |
| Ownership fraction (OWN) | **UI** | `ownership_fraction` per account | `account_shares` gives access only |
| Debt: currently due (ps D1) | **UI** | `due_amount` + `due_confirmed_at` | Card `minimum_payment` and the loan schedule are suggestions, not proof |
| Debt: outstanding principal over time (Han/Hnb D1; ALG-HAWL-03) | **DV** | liability account `balances.end_balance` per day | Includes accrued interest or fees unless the provider separates them |
| Debt: interest component (D2) | **DV** / **UI** | `payment_breakdown(as_of:)` when the rate and term are set; otherwise the user enters it | Undefined for cards and most imported loans |
| Debt: creditor type, purpose (D1, D3) | **UI** | per-liability setting | Not in Sure |
| Surplus non-zakatable assets (Maliki D1) | **UI** / **DV** | sum of personal-use account values as a suggestion, confirmed by the user | Basic needs vs surplus is a judgement |
| Unpaid prior zakat (D4) | **UI** / **NEW** | user-entered amount; a payment ledger would be NEW tracking | Sure has no payment records (v0.7 PAY-01) |
| Receivable strength (R1, R2) | **UI** | category `receivable` + strength (strong/doubtful) | — |
| Fund / ETF eligible fraction (S2) | **UI** | `eligible_fraction` | No look-through data |
| Company-paid zakat (S1-003) | **UI** | confirmation flag | — |
| Pension withdrawable (P1) | **UI** | boolean + fraction | — |
| Crypto kind (C1) | **UI** | coin / stablecoin / staking / locked | Crypto accounts do not say which |
| Acquisition lots (H3, ALG-LOT-01) | **DV** (partial) | external inflows = `transactions` where `kind = standard` and `amount < 0` (inflow) on included accounts, minus `transfers`; labels `Dividend` and `Interest` separate income from growth | See §3 |
| Acquisition type: salary, gift, inheritance (H3) | **UI** (optional) | category names are user-defined; not needed by the algorithm, because every external inflow is a lot under M/S/Hb | Only matters for explanations |
| Spending order of lots | **NR** | no record says which money was spent | Bracketed (LOT-001), never inferred |
| Historical classifications and settings | **NR** | settings are current-only by design (v0.7 §10) | Historical runs are labelled "current settings applied to past dates" |
| Intraday continuity | **NR** | daily closes only | A dip inside a day is invisible (v0.7 §5) |
| External wealth outside Sure | **NR** | — | The user may attest a hawl start (override with a reason) |
| Backdated add, edit, delete | **AV** | `Entry#sync_account_later` (entry.rb:513) re-materialises balances from the changed date; the engine reads fresh balances (G26/G27) | Result is PENDING while syncing |

## 3. Are daily aggregate balances enough for school-specific hawl?

- **ps_local_v1 and hanafi_v1: yes.** Both need only the pool total per day: continuous or endpoint tests, plus a pooled date. Debts for Hanafi come from liability balances, with the interest caveat.
- **maliki_v1, shafii_v1 and hanbali_v1: no; balances alone are not enough.** Each acquisition needs its own hawl. Sure's entries do record each external inflow with its date and amount, so the *acquisitions* can be derived (DV, partial). What was *spent* from which acquisition was never recorded (NR). The engine therefore brackets FIFO and LIFO and reports a range when they differ (G07). This follows the rule "do not claim aggregate balances recover acquisition history that was never recorded".
- **Shafi'i separate pools** need per-metal weights. Those exist only through user input (UI) and are current-only.
- **Debt inside the hawl (ALG-HAWL-03)** uses the daily balances of liability accounts (DV). It is reliable only when the loan or card was linked or entered from its start.

## 4. Double-counting rules

| Risk | Rule |
|---|---|
| Internal transfers | Exclude `transfers` pairs and `kind ∈ {funds_movement, cc_payment, loan_payment, investment_contribution}` from lots. Balances already net out, so A(d) is unaffected. |
| Investment account and its holdings | Use the account's `end_balance` (cash + holdings) **or** holdings + `end_cash_balance`, never both |
| Dividends and rent received | Count them once, as cash in the receiving account. Never add them again to the source asset's value (the income-share value is 0 under ps and PS11). |
| Company-paid zakat | If confirmed, the share value fraction is 0; dividends are still counted as cash |
| Receivable later received | The receivable setting must be zeroed when the cash arrives. The engine warns if a receivable account balance and a matching inflow coexist. |
| Shared accounts | Each family member's assessment applies only their own `ownership_fraction`. The fractions of all owners should sum to ≤ 1; the engine warns when they exceed 1. |
| Liability shown as an asset | Liabilities are positive in Sure. Never negate them into A(d), and treat negative cash (overdraft) once, as debt (v0.7 §8). |
| External assets | Only accounts in Sure count, unless the user adds an OtherAsset account for them |

## 5. Privacy and authorization

- Every read is scoped to `Current.family` and to `Account.accessible_by(Current.user)`.
- Access is not ownership.
- Another member's settings and private balances never appear, not even inside a total.
