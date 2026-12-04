# Smart Zakat System: autonomous build task

You are working alone for several hours while the developer is away. Build the
complete Smart Zakat System inside this existing Sure application (Rails 8.1,
PostgreSQL, Hotwire, ViewComponent, Tailwind design system), test it, commit
it feature by feature, and push the branch. Do not wait for review between
features: decide, record the decision in the progress log, and keep going.

Stop and wait for the developer only for an action that is destructive or
cannot be undone (deleting data, rewriting git history, touching main). For
anything else that is unclear, pick the safest reasonable option, write it in
docs/zakat/PROGRESS.md under "Decisions", and continue.

## 0. Read first

1. docs/zakat/rulebook-draft.yml: the Zakat rulings, the position of each of
   the four schools, and their references in a machine-readable form. Move it
   to config/zakat/rulebook.yml and load it from there. It is the single
   source of truth for rulings in the code, the UI and the AI assistant.
2. AGENTS.md and docs/llm-guides/ (architecture.md, goals.md,
   gating-a-preview-feature.md, design-system.md, ui.md, ai-pipeline.md): the
   project's own conventions. Follow them.

If docs/zakat/PROGRESS.md already exists, you are resuming: read it, continue
from the first unfinished step, and do not redo finished work.

## 1. Hard rules

- Work only on branch `feature/smart-zakat`. Create it from the current commit
  if it does not exist. Never commit to or push `main`. Never force-push. Never
  rewrite or discard existing commits or uncommitted changes you did not make.
- `origin` is the team repository (amro09/sure_hackarhon). Verify with
  `git remote -v` before pushing. Push only `feature/smart-zakat`, only to it.
- Never commit .env files, keys, tokens or secrets. Never print secret values.
- Preserve all existing functionality, data and tables. Add new tables only;
  do not alter or drop existing tables or columns.
- No rebuilding, no unrelated refactors, no duplicate functionality. Reuse the
  existing models, services, components, auth and APIs listed below.
- Do not remove or weaken existing tests.
- No fake data presented as real, no mock implementations presented as real
  features, no buttons or links that do nothing.
- Every user-facing string goes through `t()` with keys in
  `config/locales/views/zakat/en.yml` (and models/zakat for model errors).
- Follow the design system: functional tokens only, `DS::*` components,
  `icon` helper, `privacy-sensitive` on every money figure.
- Do not claim religious approval or certification anywhere. Show a short
  disclaimer on the dashboard, calculator and reports: the figure is an
  estimate under the user's chosen settings; consult a qualified scholar.
- Never invent a ruling or a reference. Only rulings and references in the
  rulebook may appear in the UI or the assistant. Unverified questions must
  not be coded as rulings: offer them as plain user choices labelled "not
  covered by the rulebook; decide with your scholar".
- New dependencies only when there is no way to meet a requirement without
  one. One is pre-approved: `prawn` (and `prawn-table` if needed) for
  downloadable PDF reports. Add each to the Gemfile with a comment saying why.

## 2. Decisions already made

- Zakat is per user, by ownership. Accounts the user owns count 100% unless
  another member has claimed a share. Accounts shared with the user count 0%
  until the user sets their own share. The shares on one account can never
  total more than 100% (validate across all profiles in the family). This
  prevents double counting in families that share all accounts by default.
- Data isolation: always scope through `Current.user` and
  `Account.accessible_by(user)` (see BalanceSheet::AccountTotals). Zakat
  figures must never appear in family-wide surfaces (the Insights feed is
  family-wide, so do not put amounts there).
- Methodology: presets `hanafi`, `maliki`, `shafii`, `hanbali`, plus `custom`
  (starts from a preset; each disputed rule can be changed to any option the
  rulebook lists). The user must choose; there is no silent default school.
  Store the resolved rules and the rulebook version with every saved
  calculation.
- Nisab basis is a separate user setting: gold (85 g) or silver (595 g).
- Hawl uses the Hijri calendar. Use the tabular (arithmetic) Islamic calendar
  computed in Ruby, and say in the UI that it can differ by a day or two from
  moon-sighting or Umm al-Qura calendars. A Hawl ends on the same Hijri day and
  month one Hijri year later (clamp day 30 to 29 when needed). Rate 2.5% from
  the rulebook.
- Metal prices: use the existing `ExchangeRate.find_or_fetch_rate(from: "XAU" /
  "XAG", to: currency, date:)`. Rates are per troy ounce (31.1034768 g). This
  was verified working on 2026-12-04 through the keyless Frankfurter fallback
  (XAU/ILS 12089, XAG/ILS 147.43). Show the source (provider name and pair)
  and the date. Fall back to a user-entered price per gram with its date. If
  neither exists, show the price as missing and block saving a final
  calculation; never treat a missing rate as 1:1.
- Payments are record-only. Stripe in this app only bills Sure's subscription;
  there is no gateway that pays a third party. Label the form clearly ("Record
  a payment you made"). Allow optionally linking an existing transaction the
  user can see (suggest ones in the "Gifts & donations" category).
- Everything is gated behind the existing preview-features flag
  (`require_preview_features!`, `preview_gated_nav_item`).

## 3. Suggested design (adapt if the code tells you better)

Namespace `Zakat` (module with `table_name_prefix "zakat_"`), models in
app/models/zakat/, controllers in app/controllers/zakat/ plus ZakatController.

New tables (one migration):
- `zakat_profiles`: family_id, user_id (unique), currency, methodology,
  rule_overrides jsonb, nisab_basis, hawl_start_on, manual gold/silver price
  per gram + manual_prices_on, notification preferences (due, missing info,
  nisab changes, unpaid, reminder_days_before), notification_log jsonb,
  calendar_feed_token (unique).
- `zakat_account_settings`: profile, account (unique pair), treatment
  (auto/include/exclude), intent (personal_use/trade/trade_waiting/rental/
  investment), ownership_ratio, due_within_year_amount.
- `zakat_manual_assets`: profile, name, kind (cash, gold, silver, stocks,
  investment, business_inventory, commercial_real_estate, receivable,
  other_asset, short_term_debt, long_term_debt), amount, currency,
  weight_grams, purity, usage (investment/personal_jewelry/trade/
  trade_waiting), collectability (expected/doubtful), due_within_year_amount,
  valued_on, note.
- `zakat_calculations`: frozen yearly snapshot: hawl dates, Hijri label,
  methodology, rules jsonb, rulebook version, nisab basis, prices + source +
  date, nisab, totals, rate, due, currency, breakdown jsonb (every line with
  source, value, rule applied, reason), steps jsonb. Unique per profile and
  Hawl end.
- `zakat_payments`: profile, optional calculation, optional transaction
  (unique), amount, currency, paid_on, beneficiary, optional beneficiary
  category (the eight categories of Zakat recipients), note.
Use DB check constraints, UUID keys, decimal(19,4) money with a currency
column, and foreign keys with ON DELETE CASCADE / NULLIFY so deleting a user,
family, account or transaction never breaks.

Core objects (POROs, no service-object directories):
- `Zakat::Rulebook`: loads config/zakat/rulebook.yml; resolves rules for a
  methodology; returns references per rule.
- `Zakat::HijriDate`: Gregorian <-> tabular Hijri, next_year, month names.
- `Zakat::MetalPrices`: live / manual / simulation price per gram + source.
- `Zakat::AssetCollector`: turns accessible active accounts (scaled by
  ownership, converted with `Money#exchange_to`, catching
  `Money::ConversionError` as missing info) and manual assets into items,
  each marked automatic or manual. Map account types: Depository (cash/bank;
  hsa = restricted), Investment (gold subtypes gold/gold_etf/gold_mf/sgb;
  retirement subtypes; else stocks), Crypto, Property (personal subtypes vs
  commercial/investment/plot/agri_land which need an intent), Vehicle,
  OtherAsset (needs classification), CreditCard and OtherLiability
  (short-term), Loan (long-term; due within a year = user figure, else 12 x
  `Loan#monthly_payment` capped at the balance, else unknown).
- `Zakat::Calculator`: applies the resolved rules line by line and returns a
  result with every line's inclusion, Zakatable amount, the rule key that
  decided it, a plain-language reason, the steps (total assets, deductions,
  net, Nisab comparison, rate, due), and a missing-information list. It must
  support: jewellery rule, debt deduction (full / due within a year /
  none), combining gold, silver and money for Nisab or testing them
  separately, money acquired during the Hawl (join the Hawl vs a separate
  Hawl; for the separate case on bank and cash accounts, use the lowest
  balance during the Hawl from the `balances` table and label it an
  approximation), and the Maliki waiting-trader rule. Never assume an asset
  is Zakatable: personal home and vehicle are excluded, commercial property
  and OtherAsset need the user's classification, retirement accounts are
  included only after the user confirms (shown as missing until then).
  It accepts overrides for the simulator and never writes anything.
- `Zakat::HawlTracker`: current Hawl start/end (from the last final
  calculation or the profile), days left, status (not started, in progress,
  due), a series of Zakatable money vs Nisab over the Hawl from `balances`,
  and a suggested start date (first date balances crossed today's Nisab,
  labelled as an estimate).

Reuse points (add, don't rewrite): `ApplicationHelper` nav helpers and the
nav array in `app/views/layouts/application.html.erb` (desktop entry);
`plans/show.html.erb` card for mobile; `Assistant::PREVIEW_FUNCTION_CLASSES`
for AI tools; `config/schedule.yml` for the daily job; the bills ICS feed
(`BillsFeedsController`) as the pattern for a Zakat calendar feed;
`layouts/print.html.erb` for print view; `Family::DataExporter` and
`Family::FinancialDataReset` must include the new tables; `User`/`Family`
associations with dependent destroy.

## 4. The 12 features (build in this order)

For each feature: implement, write tests, run the tests for it, fix failures,
update PROGRESS.md, then commit with a clear message
(`feat(zakat): <feature>`). Then move to the next one.

1. Foundation: rulebook moved to config/zakat, migration, models,
   validations, Rulebook, HijriDate, MetalPrices, preview gate, nav entry,
   empty states. Tests: model validations, ownership share limit, Hijri
   round-trip over many years and known dates (2026-02-18 = 1 Ramadan 1447;
   2026-12-04 = 23 Jumada al-Akhirah 1448 on the tabular calendar).
2. Automatic financial data integration (AssetCollector + assets page showing
   automatic vs manual, ownership share editing, accounts shared with the user
   that they can claim a share of, missing-information list).
3. Asset management: add / edit / remove manual assets for every kind listed.
4. Liabilities and debt management: manual debts, short vs long term, due
   within a year, configurable deduction rule, shown in the breakdown.
5. Smart calculation engine + detailed breakdown with reasons and references.
   Tests: known scenarios computed by hand for each school (at least one per
   preset, plus custom), below-Nisab, mixed currencies, missing price,
   shared account at 50%, debt rules, jewellery rule, Shafi'i separate pools.
6. Live Nisab and market valuation: price source and date shown, manual
   fallback in settings, multiple currencies (profile currency defaults to the
   family currency). Test the fallback by stubbing the rate lookup.
7. Hijri calendar and Hawl tracking: Hawl dates in both calendars, status,
   chart of wealth vs Nisab over the Hawl (D3 via a Stimulus controller, like
   existing charts), suggested start date, explanation of the methodology,
   and an ICS calendar feed of the due date with a revocable token.
8. AI Zakat assistant: assistant functions (summary with breakdown and
   missing info; rulings lookup that returns only rulebook text and
   references; classification help). Instructions in the function
   descriptions: never invent rulings or references, separate general
   information from disputed opinions, ask for missing information. Add an
   "Ask the assistant" entry on the Zakat pages that starts a chat. Respect
   `Ai.available?` and the user's AI switch. Test the functions directly (no
   live LLM calls).
9. Smart notifications: a daily job (config/schedule.yml) that, per user with
   a profile and per their preferences, sends reminders for upcoming due date,
   Hawl completion, Nisab crossing, missing information and unpaid Zakat. Use
   the existing mailer setup (ApplicationMailer/SMTP) and send each reminder
   once (notification_log). Also show the same alerts in-app on the Zakat
   dashboard. Notification preferences live in Zakat settings. Test with
   ActionMailer test deliveries and time travel.
10. Zakat payment and tracking: record, list, delete payments; paid vs
    remaining per calculation; optional transaction link; beneficiary and
    category.
11. Reports and historical records: save a final calculation for a Hawl,
    history list, annual report page (asset breakdown, liability breakdown,
    steps, prices and source, payments, comparison with the previous year),
    print view, downloadable PDF (prawn), CSV export of history.
12. What-if simulator: change line values, add hypothetical assets and
    liabilities, change metal prices, compare all four schools side by side
    on the same inputs, and show the change versus the real figure. Nothing
    is saved. Test that a simulation leaves the database unchanged.

Also add read-only and record endpoints under `/api/v1/zakat` (summary,
calculations index/show, payments index/create, manual assets
index/create/update/destroy) following `Api::V1::BaseController` (scopes,
guest writes rejected, ownership checks), with Minitest tests and rswag docs
in spec/requests/api/v1/ as AGENTS.md requires.

Dashboard (feature 1 grows with each feature): total Zakatable assets,
eligible liabilities, net Zakatable wealth, current Nisab (with price source
and date), estimated Zakat due, Hawl status, upcoming Zakat date (Hijri and
Gregorian), paid and unpaid amounts, missing information, alerts.
Responsive for desktop and mobile; clear loading, empty, success and error
states.

## 5. Testing and verification

- Before any change: run the full test suite once (`bin/rails test`) and save
  the summary (counts, failures) in PROGRESS.md as the baseline. Failures that
  exist before your work are not yours to fix; list them.
- The environment is slow (requests take seconds), so during development run
  only the relevant tests (e.g. `bin/rails test test/models/zakat`).
- After all features: run the full suite again and compare with the baseline;
  any new failure must be fixed. Also run `bin/rubocop`, `bundle exec
  erb_lint` on new views, `bin/brakeman` and `bin/rails db:migrate:status`.
  Fix what your changes caused.
- Run `bin/rails db:migrate` and `db:rollback` then `db:migrate` again to
  prove the migration is reversible.
- Check every new page renders for a user with preview features on, and
  redirects for a user without. Check another user in the same family cannot
  see or change your Zakat data (controller and API tests).
- Production build check: `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1
  bin/rails assets:precompile` (then remove the generated public/assets so
  they are not committed).

## 6. Delivery

- Keep docs/zakat/PROGRESS.md updated after every feature: what is done,
  tests run and results, decisions made, anything blocked.
- Add docs/llm-guides/zakat.md describing the feature for future developers,
  the way goals.md does for Goals.
- When everything passes: verify `git remote -v` shows amro09/sure_hackarhon,
  verify the branch is feature/smart-zakat, review `git status` and the full
  diff for secrets or stray files, then `git push -u origin feature/smart-zakat`.
  Do not open or merge into main.
- If something critical still fails, do not push broken code: commit locally,
  and describe the blocker in the report.
- Finish with docs/zakat/FINAL_REPORT.md (also committed): summary of the 12
  features (done / partly done / blocked, with why), created and modified
  files, database changes, new routes and APIs, tests run with results versus
  baseline, production build result, known limitations, integrations that
  need credentials, commit hashes and push status.
