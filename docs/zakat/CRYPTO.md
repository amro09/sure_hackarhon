# Smart Zakat: cryptocurrency (draft policy)

Date: 5 December 2026. Branch `feature/smart-zakat`.

The specification is [SURE_CRYPTO_ZAKAT_IMPLEMENTATION_v1.1.md](research/crypto/SURE_CRYPTO_ZAKAT_IMPLEMENTATION_v1.1.md) (CZ01–CZ13, the data contract, the states and T01–T17). Its sources are in [SURE_CRYPTO_ZAKAT_SOURCES_v1.1.md](research/crypto/SURE_CRYPTO_ZAKAT_SOURCES_v1.1.md) (CR02–CR11).

This is a product feature under a **draft** policy. It is not a fatwa, and it is not a ruling on whether any asset may be held or traded.

## 1. Policy

- **One policy:** `crypto_nzf_draft_v1`, from the National Zakat Foundation guidance (CR02), with CR03 as supporting evidence. It is stored in `config/zakat/crypto_assets.yml`.
- **Status:**
  - `approval_status: draft`; `approved_by` and `approved_at` are null.
  - The app treats the policy as approved only if all three say so. Nobody has filled them in.
- **Scope:**
  - There is no Palestinian crypto path, no CR01, and no choice of authority for crypto (spec v1.1 §1, §2, §10).
  - No Nisab, Hawl or debt rule was changed.
- **Allowlist:**
  - It is keyed by a stable asset id, not by a ticker: `bitcoin` (CZ01) and `litecoin` (CZ02), the two coins CR02 names.
  - Any other coin, including a ticker typed as an id (for example "BTC"), is REQUIRES_REVIEW.

## 2. Modes

| Mode | Where it is set | What crypto does |
|---|---|---|
| Production (the default) | `zakat_profiles.crypto_demo_mode = false` | An eligible holding is **REQUIRES_REVIEW** (`policy_not_approved`). The assessment has no final amount (`zakat_due` null, never zero). It gives `known_subtotal` (the net wealth that is known) and, when that alone reaches Nisab, a `conditional_estimate` |
| Demo: "Contemporary estimate (NZF draft, not approved)" | The member's switch in Digital assets (`PATCH /zakat/crypto_mode`). The profile form does not accept this field | CZ01/CZ02 holdings count as money through the same engine. They use the member's methodology, Nisab basis, Hawl and debt rules. Every crypto figure is labelled as a conditional estimate under a draft policy, not a ruling on permissibility. The page warns that this mixes NZF's classification with the member's own Nisab basis; NZF itself uses 612.36 g of silver for mixed wealth (CR10) |

**Change to today's default:** Crypto accounts used to count at market value. While crypto handling is on (`ZAKAT_CRYPTO_ENABLED`, default `true`), they are REQUIRES_REVIEW lines in both modes. Sure does not know which coin an account holds, so they are CZ13.

To count such an account's coins, the member adds them as holdings and excludes the account in its settings. The account and its coins are then never both counted.

## 3. Architecture (one pipeline)

| Piece | Role |
|---|---|
| Migration `20261205090000_add_crypto_holdings_to_zakat` | Extends `zakat_manual_assets` with kind `crypto` and nullable columns. It adds check constraints and a unique index on (profile, asset_id, holding_ref) for crypto. It adds `zakat_profiles.crypto_demo_mode`. It is reversible, and no existing column changed |
| `Zakat::CryptoPolicy` | The policy, allowlist, flag and constants |
| `Zakat::CryptoClassifier` | A PORO. It returns `{cz_code, state, reason_key, source_ids}` per v1.1 §3, checking in order: holding type, then access, then asset class and allowlist, then the data (quantity, share, acquisition date, price and price date) |
| `Zakat::AssetCollector#crypto_item` | value = quantity × owned_share × unit_price × the dated rate to the profile currency. It uses BigDecimal and rounds nothing before aggregation. A Crypto account keeps its existing balance value and is never added to its holdings |
| `Zakat::Calculator#crypto_line` / `#crypto_outcome` | Maps each state onto the line, then onto the result. Unresolved crypto plus some counted crypto gives `partial_estimate`; otherwise any review gives `requires_review`, and any missing data gives `missing_information` (NEEDS_DATA). Lines carry the CZ code, state, reason, CR ids, price, price date and source |
| `Zakat::HawlTracker` | The continuity scan counts crypto only where the calculation does: an eligible holding in demo mode. A Crypto account never keeps a Hawl alive while crypto handling is on |
| UI | Digital assets on the Zakat assets page. Crypto accounts are listed once, there and not among the accounts. It has the Add holding form, a state pill and reason per line, the mode switch with its warning, and the note that keys, seed phrases and passwords are never asked for |

**Prices:**
- There is no new provider; Frankfurter has no crypto.
- A holding uses its manual unit price, with its date and source.
- A price dated after the valuation date, more than 7 days before it, or missing gives NEEDS_DATA. Today's price is never substituted.
- **Real-provider verification: BLOCKED.** There is no crypto price provider in the app, and none was added (out of scope today). No real crypto quote was fetched or tested.
- Holdings on exchange accounts are not read (see gaps).

### Simulator and property tests (P1)

- **What if:** a hypothetical buy of an allowlisted coin (extra kind `crypto_bitcoin` / `crypto_litecoin`), a sale (the holding's value set to 0, plus a cash extra), and a crypto price change in percent (-100 to 1,000). Nothing is saved, and the same policy applies: counted only in demo mode.
- **Property tests:** splitting across wallets, order, zero quantity, proportional ownership, rounding after aggregation, unresolved holdings never complete, production never counts, duplicate import refused.

## 4. Evidence matrix (CZ ↔ CR ↔ tests)

| Rule | State | CR | Tests (`test/models/zakat/crypto_*`) |
|---|---|---|---|
| CZ01 BTC spot | ELIGIBLE (demo) / REQUIRES_REVIEW (production) | CR02, CR03 | classifier CZ01; T01, T02, T03, T04, T05, T06, T08, T17 |
| CZ02 listed currency-like coin | same | CR02 | classifier CZ02 |
| CZ03 resale token | REQUIRES_REVIEW (no trade-goods path built) | CR02, CR03, CR08 | classifier CZ03–07 |
| CZ04 stablecoin | REQUIRES_REVIEW; no peg assumed | CR05 | T10 |
| CZ05 utility | REQUIRES_REVIEW | CR02, CR05 | T16 |
| CZ06 security token | REQUIRES_REVIEW | CR05 | classifier |
| CZ07 NFT | REQUIRES_REVIEW | CR02, CR03 | T09, demo |
| CZ08 staking | REQUIRES_REVIEW | CR07 | classifier CZ08/11/12 |
| CZ09 mining / airdrops | Not a separate input; such a holding is entered as type "other" (CZ13 review) | CR07–09 | — |
| CZ10 lost / frozen / locked | REQUIRES_REVIEW, not exempt | CR07 | T11 |
| CZ11 lent / DeFi / collateral | REQUIRES_REVIEW | CR07 | classifier |
| CZ12 derivatives | REQUIRES_REVIEW | CR07, CR04 | classifier |
| CZ13 unknown coin or missing data | REQUIRES_REVIEW or NEEDS_DATA | — | classifier; T07, T12 |
| T13 duplicate holding | rejected (model, unique index, form) | — | classifier T13; controller T13/T14 |
| T14 negative quantity / invalid price | validation error | — | classifier T14; controller |
| T15 sold coin | quantity 0 → not counted; the proceeds count as cash | — | T15 |
| Regression | without crypto, results are identical in both modes and with crypto off | — | "without crypto the result is the same…" |

## 5. Test results (5 Dec 2026)

```
bin/rails test test/models/zakat test/controllers/zakat test/controllers/zakat_controller_test.rb \
  test/controllers/api/v1/zakat test/models/assistant/function/zakat_tools_test.rb \
  test/mailers/zakat_mailer_test.rb test/jobs/zakat_reminders_job_test.rb
```

The full counts are in `PROGRESS.md` ("Crypto"). The new files are:
- `crypto_classifier_test.rb`;
- `crypto_calculator_test.rb`;
- `crypto_demo_test.rb`;
- `crypto_holdings_controller_test.rb`.

## 6. Security notes

- No keys, seed phrases, passwords or withdrawal access are requested or stored, and there is no wallet connection.
- Holdings are always looked up on the signed-in member's own profile. Another member gets 404 on read, edit and delete (tested).
- Every crypto route is behind the preview gate.
- With `ZAKAT_CRYPTO_ENABLED=false`, the crypto routes return 404 and the engine behaves as before (tested).
- The demo mode can be changed only through its own action; the profile form ignores it (tested).
- Money figures on the page are `privacy-sensitive`.

## 7. Remaining gaps (not built today)

- Stablecoin backing and redemption checks.
- Formulas for staking, mining, airdrops, DeFi and derivatives.
- NFT valuation.
- An automatic crypto price provider, and reading the holdings or securities of exchange accounts.
- An Arabic UI.
- Production approval of the policy, its Nisab basis and its Hawl and debt integration. These are the v1.1 §10 questions for a reviewer.
- The CZ03 trade-token path (behind review; no flag built).
- In the Hawl scan, a demo holding is valued at its one stored price for every day (as manual stocks are today). There is no daily crypto price history.
