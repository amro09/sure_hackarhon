# Zakat — UI / Browser Verification

Date: 2026-12-05.

**Environment.** The local development server at http://localhost:3000 (Rails 8.1, development database), viewed in the in-app browser pane.

**Data.**

- Sign-in: the seeded demo user from `Demo::Generator`, the project's own seed credentials.
- The household is the seeded demo data.
- A Zakat profile was created through the settings form:
  - Palestinian Dar al-Ifta methodology, gold Nisab, USD;
  - manual prices of 122.82 USD/g gold and 1.495 USD/g silver (the real COMEX closes of 2026-12-04, divided by 31.1034768), dated 2026-12-05;
  - Hawl start 2025-12-01.

**What this is not.** It is not a test of a real person's data, and not an automated browser test committed to the suite.

## 1. Pages checked

| Page | Check | Result |
|---|---|---|
| `/zakat` (setup state) | The setup card appears before a profile exists; the disclaimer is shown | PASS |
| `/zakat/profile/new` | Form fields, rulebook references, no default methodology ("Choose…"), save | PASS: profile saved (POST /zakat/profile, redirect to edit) |
| `/zakat` dashboard | A non-definitive result shows **no amount**: "Estimated Zakat: Unknown — Missing information; the amount is not final" (F-APP-11/12) | PASS |
| `/zakat` dashboard | Nisab card: 85 g × the provider price, with the source, pair and date ("Frankfurter · XAU/USD · 12-04-2026") | PASS |
| `/zakat/calculator` | The 10 missing inputs are listed; "The amount cannot be estimated until the missing information is provided"; the overdrawn savings account is listed as a debt input (F-APP-03) | PASS |
| `/zakat/calculator` | Continuity line: "Your balances start on 12-04-2026; days before it are unknown, so the start of your Hawl is estimated" (F-APP-07) | PASS |
| `/zakat/hawl` | **Before the fix:** "Due now / The Hawl is complete" and "your Hawl is unbroken", although the same page said the start was estimated | **FAIL, found here (UI-01)** |
| `/zakat/hawl` | **After the fix:** "Period ended; not verified / The Hawl period has ended"; the "unbroken" line is hidden when continuity is estimated | PASS |
| All three Zakat pages | No "translation missing" in the HTML | PASS |
| `/zakat/calculator`, `/zakat/hawl` | Every money value in `<main>` sits inside a `.privacy-sensitive` element (71 and 52 values; 0 unmasked) | PASS |

## 2. Defect found and fixed: UI-01

**Problem.** `HawlTracker#status` is a calendar status: the Hawl's period has ended. Both the dashboard card and the Hawl page showed it as "Due now", even when continuity could not be verified. That is the user-facing form of F-APP-07.

**Fix.**

- `HawlTracker#display_status` returns `:due_unverified` when the period has ended and `continuity.estimated` is true. Both views use it.
- `status` itself is unchanged, because the reminders and the yearly-record check depend on it.
- New translation: `zakat.hawls.statuses.due_unverified`.
- The `days_left.zero` text was changed from "The Hawl is complete" to "The Hawl period has ended".

**Test.** `verification_regressions_test.rb`, "F-APP-07 (UI)".

## 3. Open UI items (not fixed)

**UI-02.** The Hawl chart's explanation still says the series is "at today's share, exchange rates and Nisab", and its line is labelled "Today's Nisab". Since H-04 the series compares each week with that week's own Nisab, so the copy should be revised. It is not changed here because it needs the chart's legend and data shape reviewed together.

**UI-03.** Smaller observations:

- The browser pane is narrow, so the settings form's Save button sat below the fold, behind the AI-chat side panel. This is a layout issue of the pane width, not of the Zakat code.
- The development query log showed repeated `zakat_calculations` lookups from `HawlTracker#last_calculation` on the dashboard. This is a possible N+1 query and should be profiled.

## 4. Not covered

- No automated system (Capybara) test was added for these pages.
- Mobile layout, RTL (Arabic) rendering and screen-reader behaviour were not checked in this round.
