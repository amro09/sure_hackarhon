# Crypto Zakat: judge demo (SYNTHETIC data)

Every number here is **synthetic**: synthetic prices, not market quotes.

- **Gold:** 10,000 / 85 ILS per gram, so the gold Nisab is 10,000 ILS.
- **Bitcoin:** 100,000 ILS per BTC.

The policy is the draft `crypto_nzf_draft_v1` (CR02). It is not approved and it is not a ruling on permissibility.

## 1. Run it

```
bin/rails zakat:crypto_demo
```

The task creates (or resets) its own user, `zakat-crypto-demo@example.com`, in its own family. It never touches another member's data and refuses to run in production. The password is the `Demo::Generator` seed password.

Its profile has:
- Hanafi rules, gold Nisab basis, currency ILS;
- a Hawl that started 360 days ago, so it is complete today;
- SYNTHETIC cash of 7,000 ILS;
- SYNTHETIC Bitcoin: 0.04 BTC at 100,000 ILS, which is 4,000 ILS.

The task passes the exact synthetic gold price to the engine as a price override. Otherwise a stored or live gold price would win.

## 2. Expected output

| Scenario | Status | Final Zakat | Known subtotal | Conditional estimate |
|---|---|---|---|---|
| 1. Demo mode: cash 7,000 + 0.04 BTC (CZ01 eligible) | `due` | **275** | — | — |
| 2. Production mode: same holdings (BTC: REQUIRES_REVIEW, `policy_not_approved`) | `requires_review` | **null** | 7,000 | — (7,000 is below Nisab) |
| 3. Demo mode + a SYNTHETIC NFT (CZ07, REQUIRES_REVIEW) | `partial_estimate` | **null** | 11,000 | 275 (not final) |

`test/models/zakat/crypto_demo_test.rb` checks these figures.

## 3. In the browser

1. Sign in as `zakat-crypto-demo@example.com` and open **Zakat → Assets**.
2. Look at **Digital assets**. It shows:
   - the policy note and "Sure never asks for private keys, seed phrases or passwords";
   - the mode switch and its warning;
   - one line per holding, with its CZ code, CR source ids, state pill, reason, and quantity × price on its date from its source.
3. Switch the mode. The Bitcoin line moves between "Conditional estimate" and "Requires review".
4. **Add holding** opens the form. Try a negative quantity, or the same asset in the same wallet a second time: both are refused (T14, T13).

**Note:** the pages use the app's normal gold price (live, stored or manual) for the Nisab. On a database that holds a real gold price, the Nisab on screen is the real one, not 10,000, so the amounts differ from the table above. The states and statuses do not. The exact figures come from the rake task.
