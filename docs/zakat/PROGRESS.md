# Smart Zakat: progress log

Branch: `feature/smart-zakat`. Task: [TASK.md](TASK.md).

## Status

| Step | State | Commit |
|---|---|---|
| 0. Task + rulebook committed | done | b6c37011c |
| Baseline test run | done | (no commit) |
| 1. Foundation | done | 07e2ce87a |
| 2. Automatic financial data integration | done | 7b727ab34 |
| 3. Asset management | done | 01de8c1ef |
| 4. Liabilities and debt management | done | 9a2ebf9de |
| 5. Calculation engine + breakdown | done | 90f0197f5 |
| 6. Live Nisab and market valuation | done | 44ab0371c |
| 7. Hijri calendar and Hawl tracking | done | ca18435d8 |
| 8. AI Zakat assistant | done | 1d98aa575 |
| 9. Smart notifications | done | 01e973ce9 |
| 10. Payments and tracking | done | f819efb00 |
| 11. Reports and history | done | 5e37df829 |
| 12. What-if simulator | done | 9e8a269b4 (+ 7145a74a5 dashboard update) |
| API `/api/v1/zakat` | done | 423a5b544 |
| Export and data reset | done | 10b8d0418 |
| Crypto P0-1: holdings data + CZ classifier | done | fc2c26f94 |
| Crypto P0-2: engine integration, T01–T17 | done | 8ca97ca26 |
| Crypto P0-3: Digital assets UI | done | e2f1919eb |
| Crypto P0-4: docs + synthetic judge demo | done | a6d9dd07e |
| Crypto P0-5: checks, this log, push | done | see "Crypto" below |
| Crypto P1: property tests | done | 85c081de2 |
| Crypto P1: simulator (buy, sell, price change) | done | see git log |
| Final verification, guide, push, report | done | see below and FINAL_REPORT.md |

## Baseline

Run on commit b6c37011c (main + task docs, before any Zakat code), from a
separate worktree so in-progress edits could not leak in, with
`PARALLEL_WORKERS=4 bin/rails test`:

    20275 runs, 122256 assertions, 0 failures, 0 errors, 9 skips (482.6 s)

No pre-existing failures. Two earlier attempts were lost to container
disconnects (the first ran with the default 28 workers and saturated the CPU).

## Decisions

- Navigation: the Zakat rail entry is desktop-only (the mobile bar is full,
  as for Portfolio); mobile users reach Zakat through a card on the Plan hub.
- Shares: an explicit `ownership_ratio` is a claim. The owner's default share
  is 100% minus every other member's claims; a member an account is shared
  with counts 0% until they claim a share. Claims across all profiles on one
  account are capped at 100%, checked under a row lock on the account.
- Hijri calendar: tabular, civil epoch (JDN 1948440), leap years 2, 5, 7, 10,
  13, 16, 18, 21, 24, 26, 29. This epoch matches both reference dates in the
  task; the astronomical epoch (JDN 1948439) is one day off for both.
- Payment recipient categories are the eight of Qur'an 9:60, stored as
  neutral keys (`poor`, `needy`, ...).
- Profile currency defaults to the family currency; the methodology and the
  Nisab basis have no default and must be chosen.
- The schema dump from this Postgres version reorders one `entries` index and
  rewrites one `push_deliveries` check; those unrelated lines were restored
  so the schema diff only adds the Zakat tables.
- The collector only describes items; inclusion is decided by the
  calculator (feature 5). Categories that count only once the member says
  what they are for: unclassified or commercial property and other assets.
  Retirement and restricted accounts (HSA, RDSP) count only once the member
  chooses Include or Exclude. Rental and investment property is not covered
  by the rulebook, so the member chooses Include or Exclude.
- Reused `frequency_fields_controller.js` for showing fields by kind rather
  than adding a near-identical Stimulus controller.
- Shares, funds, crypto and manual investments count at market value as an
  app default (the rulebook has no rule on them). The line says so and the
  member can exclude the account. Homes and vehicles are not counted by
  default, again labelled app default; trade intent makes them trade goods.
- Separate Nisab pools (combine = false): gold against 85 g of gold, silver
  against 595 g of silver, money and trade goods against the member's choice
  for that question (a question the rulebook does not cover), else their
  Nisab basis. When debts are deducted under separate pools (possible only
  through Custom), they come off money first, then gold, then silver; this is
  an app approach, documented here and in the guide.
- Manual commercial real estate and "other asset" entries count only when
  held for trade; held as an investment they are not covered by the rulebook
  and the line says to add the value as an Investment entry if a scholar
  says it counts.
- A metal entered by weight with no purity is valued as pure (24k), with a
  non-blocking notice.
- Manual metal prices are per gram in the profile currency. A currency change
  clears them (unless re-entered in the same save), since they would
  otherwise be read in the wrong currency.
- A property with no subtype is "not classified" rather than assumed to be a
  home or a business.
- Unverified questions (minor's wealth such as UTMA/UGMA/529 accounts, Nisab
  for the whole Hawl vs start and end only, money owed to the user under each
  school, valuing trade goods in gold vs silver, paying Zakat in advance) are
  not coded as rulings. Where they matter, they appear only as plain user
  choices labelled "not covered by the rulebook; decide with your scholar".
- Hawl: the next Hawl starts on the day the last saved yearly record ended,
  else on the member's start date in settings. It ends on the same Hijri day
  and month one Hijri year later (the 30th becomes the 29th in a 29-day
  month). Whether wealth must stay above Nisab for the whole Hawl is a
  member's choice the rulebook does not cover; when they choose "whole Hawl",
  a dip in the balance series is only an alert, never a reset applied for
  them.
- The Hawl chart and the suggested start date are estimates from account
  balances only (manual entries have no history), at today's shares, rates
  and Nisab. The suggestion is applied only when the member clicks it.
- Calendar feed: a random per-profile token (not signed like the bills feed,
  since it is per member and revoked by clearing the column), sessionless,
  dates only. Route `zakat_feed/:token`.
- Assistant: three read-only tools in `PREVIEW_FUNCTION_CLASSES` (so they
  follow the preview switch in chat and MCP alike). They call no model, so
  they set no `ai_feature`. Shared ground rules (rulebook only, agreed vs
  differs, not-covered questions are the user's, ask for missing
  information, no religious approval) are in every description. The "Ask the
  assistant" link shows only when `Current.user.ai_enabled?` and
  `ai_feature_available?(:chat)`; it opens the chat sidebar with a starter
  question the member can edit (`chats#new?topic=zakat`, a two-line change
  next to the insight prefill).
- Reminders: one digest email per member per day at most, with only the
  reminders not yet sent; each is keyed in `notification_log["sent"]`
  (due soon and Hawl complete per due date, a Nisab crossing per date,
  missing information per distinct set of missing items, unpaid per yearly
  record). Emails carry no amounts. Keys older than two years are pruned.
  A row lock around send-and-record prevents duplicate sends.
- Nisab crossings compare today's state with the last recorded one; a first
  reading below Nisab is a starting state, not a change. Prices missing means
  no crossing either way. A fall below Nisab says the effect on the Hawl is
  not covered by the rulebook.
- Unpaid Zakat is a reminder 7 days after the Hawl of a saved record ends.
- The dashboard shows every reminder whatever the email preferences; the
  preferences only decide what is emailed. Missing information keeps its
  existing dashboard alert rather than appearing twice.
- The job runs daily at 08:00 (server time) for active members with preview
  features on, each in their family's time zone; one member's failure is
  reported via `Rails.error` and does not stop the rest.
- Payments are records only. A payment linked to a yearly record must be in
  that record's currency; otherwise any currency (default: the profile's).
  A payment from a transaction takes the amount, currency and date the
  member left blank from it; a transaction settles at most one payment.
- Paying Zakat in advance is not covered by the rulebook: a new user choice
  (`advance_payments`: keep separate, or count toward the current Hawl when
  its yearly record is saved). The payments page shows unlinked payments made
  since the Hawl began with that choice and the "not covered" label.
- Yearly records: saved only once the Hawl has ended, both metal prices are
  known (the table keeps both prices, per the schema), and no blocking
  information is missing. The record keeps the figures of the day it is
  saved (balances have no reliable history for every account type), the
  resolved rules, the rulebook version, a price snapshot (source, provider,
  pair, date; stored as the first entry of `steps`) and every breakdown line.
  A record can be deleted (with confirmation); its payments are kept.
- With the `advance_payments` choice "count toward the current Hawl", saving
  the record links the unlinked payments made during that Hawl in the
  record's currency. Otherwise nothing is linked.
- PDF: Prawn (pre-approved; `prawn` and `prawn-table` added with a Gemfile
  comment) with built-in Helvetica so output does not depend on system
  fonts. Characters outside Windows-1252 become "?", and the PDF then says the
  print view shows them; references are listed by publisher and address.
- Simulator: a GET form, so a simulation is a URL and can never write. The
  school comparison applies each preset's rules from the rulebook to the
  same simulated inputs, keeping the member's Nisab basis and their answers
  to questions the rulebook does not cover. Hypothetical gold and silver are
  valued by amount and treated as savings (not jewellery); hypothetical
  receivables as expected to be repaid; hypothetical business stock as
  trade goods.

## Feature log

### 1. Foundation
- Rulebook moved to `config/zakat/rulebook.yml`, read by `Zakat::Rulebook`.
- Migration `20261204120000_create_zakat_tables` (five new tables, check
  constraints, UUID keys, cascade/nullify foreign keys). No existing table
  altered.
- Models `Zakat::Profile`, `AccountSetting`, `ManualAsset`, `Calculation`,
  `Payment`; POROs `Zakat::Rulebook`, `HijriDate`, `MetalPrices`, `Dashboard`.
- Preview-gated `ZakatController` (dashboard + empty state) and
  `Zakat::ProfilesController` (settings). Desktop nav entry
  (`zakat_nav_item`, desktop-only like Portfolio); a Zakat card on the Plan
  hub for mobile.
- Tests: `test/models/zakat/*`, `test/controllers/zakat_controller_test.rb`,
  `test/controllers/zakat/profiles_controller_test.rb`: 45 runs, 0 failures.
  Related suites (plans, i18n, user, family, application helper): 280 runs,
  0 failures. Rubocop and erb_lint clean.

### 2. Automatic financial data integration
- `Zakat::AssetCollector`: accessible visible accounts scaled by the member's
  share and converted with `Money#exchange_to` (a missing rate is `nil` and a
  missing-information entry, never 1:1), plus manual entries. Each item is
  marked automatic or manual, with a category from the account type and
  subtype, the loan's amount due in the coming year (member's figure, else
  12 scheduled payments capped at the balance) and, for cash accounts, the
  lowest balance since the Hawl began (from `balances`).
- `/zakat/assets`: your accounts, accounts shared with you (claim a share),
  manual entries, and the missing-information list. Per-account dialog for
  share (%), treatment (auto/include/exclude), what it is held for and the
  loan amount due this year. The dashboard shows the missing count.
- Settings gain a "questions the rulebook does not cover" section; first
  question: accounts held for a child.
- Tests: `asset_collector_test.rb` (shares, isolation, conversion, categories,
  missing info, loans, Hawl floor, manual items),
  `assets_controller_test.rb` (gate, claim, 100% cap, 404 on inaccessible
  accounts). Zakat suite: 61 runs, 0 failures. Rubocop and erb_lint clean.

### 3. Asset management
- `Zakat::ManualAssetsController` (new/create/edit/update/destroy, modal
  forms), always scoped to the member's own profile. Every kind in the task
  list. Gold and silver can be entered by weight and purity instead of a
  value. Fields that do not apply to a kind are hidden in the form (reusing
  the existing `frequency-fields` Stimulus controller, which shows groups by
  the selected value and disables hidden inputs) and cleared on save.
- Missing information gains: whether a debt owed to you will be repaid, the
  member's choice for money owed to them, and purity of metal given by
  weight (not blocking: counted as pure).
- Settings: two more questions the rulebook does not cover (money owed to you,
  expected and doubtful).
- Tests: `manual_assets_controller_test.rb` (every kind, by weight, clearing,
  errors, edit/delete, another member gets 404 and never sees your entries),
  `manual_asset_test.rb`. Zakat suite: 69 runs, 0 failures.

### 4. Liabilities and debt management
- `Zakat::DebtDeduction` applies the rulebook's `debt_deduction` rule (full,
  none, or the contemporary "due within the year") to account debts (credit
  cards and other liabilities as short-term, loans as long-term) and manual
  debts, producing `Zakat::BreakdownLine`s with the rule and a reason, and
  listing long-term debts whose amount due this year is unknown.
- Assets page: a Debts section (account and manual debts, value, amount due
  this year, amount deducted with its reason, the member's current rule with
  the schools that hold it, link to change it). "Add a debt" uses the manual
  entry form.
- The rule is configurable through the Custom methodology (any option the
  rulebook lists; "due within the year" is labelled contemporary).
- Tests: `debt_deduction_test.rb` (all three rules, unknown amounts, cap,
  excluded/unconvertible/unclaimed debts) and a controller test for adding
  debts and seeing the deduction change with the rule. Zakat suite: 76 runs,
  0 failures.

### 5. Calculation engine and breakdown
- `Zakat::Calculator` applies the resolved rules item by item and returns a
  `Result`: every line (included or not, amount counted, the rule or choice
  that decided it, a reason, approximation flag), the Nisab pools, the steps
  (total assets, deductions, net, Nisab per pool with price source, rate,
  due), and the missing-information list. Supports the jewellery rule, the
  three debt rules, combined or separate Nisab (gold, silver, money), money
  acquired during the Hawl (join, or the lowest balance since the Hawl began,
  labelled an approximation; manual entries acquired during the Hawl are left
  out), and the Maliki waiting-trader rule. It never assumes an asset counts
  and never writes. Overrides (rules, Nisab basis, prices, line values,
  hypothetical items, choices) are ready for the simulator.
- `/zakat/calculator`: steps, asset and debt lines with reasons and the
  source of each decision (rulebook rule, the member's choice, or app
  default), and every rule's chosen option, the schools holding each option,
  the rulebook note and its references. The dashboard shows Zakatable assets,
  debts deducted, net wealth and the estimate.
- Tests: `calculator_test.rb`, 16 scenarios computed by hand (one per preset
  and custom, Shafi'i separate pools in both directions, below Nisab, mixed
  currencies, missing price, shared account at 50%, debt rules, jewellery,
  acquired during the Hawl both ways, nothing assumed Zakatable, trade
  intent, scholar choice, overrides write nothing, steps);
  `calculators_controller_test.rb`. Zakat suite: 95 runs, 0 failures.

### 6. Live Nisab and market valuation
- Live gold and silver prices from `ExchangeRate.find_or_fetch_rate` (XAU,
  XAG per troy ounce, converted per gram), shown with provider, pair and
  date on the dashboard (new prices card), the calculation steps and the
  settings page. Settings gain the member's own price per gram for each
  metal, with its date, used only when there is no live rate. Without either,
  the price shows as missing and the Nisab and estimate are unknown.
- The profile currency defaults to the family currency and can be any
  currency; accounts in other currencies are converted with dated rates.
  Changing the currency clears manual prices unless they are re-entered.
- Tests: `prices_test.rb` (live source shown, fallback via stubbed lookup,
  live wins over manual, manual needs a date, currency change and
  conversion), plus `metal_prices_test.rb` from feature 1. Zakat suite:
  100 runs, 0 failures.

### 7. Hijri calendar and Hawl tracking
- `Zakat::HawlTracker`: start (last record's end, else settings), end (one
  Hijri year later), status (not started, in progress, due), days left,
  progress, a weekly series of Zakatable money from account balances against
  today's Nisab, a suggested start date, and the "whole Hawl" dip alert.
- `/zakat/hawl`: status ring, start and due dates in Hijri and Gregorian, the
  chart with an accessible data table, the suggestion (one click sets the
  start date in settings), a calendar feed card (create, copy, new link with
  a confirmation, turn off) and how the Hawl is worked out with the rulebook
  references. The dashboard gains a Hawl card with the due date.
- `zakat_feed/:token` iCal feed: one all-day event on the due date with a
  reminder `reminder_days_before` days ahead; no amounts.
- New question the rulebook does not cover: Nisab for the whole Hawl or only
  at its start and end.
- Tests: `hawl_tracker_test.rb` (dates, status, records, series, dip alert,
  exclusion, suggestion), `hawls_controller_test.rb`,
  `calendar_feeds_controller_test.rb` (sessionless, no amounts, rotation,
  revocation, preview off, no start date). Zakat suite: 121 runs, 0
  failures. Rubocop, erb_lint and the i18n test clean.

### 8. AI Zakat assistant
- `get_zakat_summary` (the member's estimate: rules applied with the schools
  holding them, Hawl, prices with source, Nisab, every line with the amount
  counted, what decided it and why, missing information, page links),
  `get_zakat_rulings` (rulebook constants and rules verbatim with options,
  schools, contemporary flags, the member's applied option, references, and
  the questions the rulebook does not cover with the member's answer),
  `get_zakat_classification_help` (items by name, or those waiting for
  input, with category, how they count, what is missing, what the member can
  change and where). All read only the caller's own profile.
- "Ask the assistant" on every Zakat page header.
- `Zakat.rule_source_label` moved out of the helper so the tools and the
  pages word decisions the same way; `AssetCollector::INTENT_CATEGORIES`
  shared likewise.
- Tests: `zakat_tools_test.rb` (registry gating, ground rules, summary
  figures, no invented estimate when a price is missing, no profile, rulings
  text and references equal the rulebook, contemporary label, not-covered
  choices, unknown topic, classification, isolation, no writes),
  `assistant_entry_test.rb` (link shown or hidden by the AI switch and
  availability, prefilled chat). Related assistant, MCP and chat suites: 137
  runs, 0 failures. Zakat suite: 145 runs, 0 failures.

### 9. Smart notifications
- `Zakat::Reminders` (due soon, Hawl complete, Nisab reached or fell,
  missing information, unpaid Zakat), `ZakatRemindersJob` in
  `config/schedule.yml`, `ZakatMailer#reminder` (HTML and text, with the
  disclaimer and a link to Zakat; `config/locales/mailers/zakat_mailer`).
- Dashboard alerts for the same reminders. Settings gain a Reminders card:
  four toggles (DS::Toggle) and the days ahead (0 to 60; 0 also drops the
  calendar alarm).
- Tests: `reminders_test.rb` (timing of each reminder, preferences, send
  once, Nisab both ways and the 30-day display, missing price, changed
  missing set, unpaid until paid, log pruning), `zakat_mailer_test.rb` (no
  amounts, link, disclaimer), `zakat_reminders_job_test.rb` (sends once,
  preview off, failure isolation, schedule entry), settings and dashboard
  controller tests. Zakat, mailer, job and i18n suites: 190 runs, 0
  failures.

### 10. Payments and tracking
- `Zakat::PaymentsController` (index, new, create, destroy), scoped to the
  member's profile; yearly records are looked up on that profile only.
- `/zakat/payments`: yearly records with due, paid, remaining and a status
  pill (paid, partly paid, unpaid) and a "record a payment for this year"
  shortcut; unlinked payments since the Hawl began; every payment with its
  recipient, Qur'an 9:60 category, record and linked transaction (opens in
  the drawer); delete with confirmation. Form: yearly record, transaction
  (Gifts & donations first, already-linked ones left out), amount, date,
  recipient, category, note.
- Tests: `payments_controller_test.rb` (record with remaining, from a
  transaction, transaction used once, currency mismatch, unknown category,
  delete, isolation from another member, advance payments shown with the
  choice). Zakat suite: 146 runs, 0 failures.

### 11. Reports and history
- `Zakat::YearlyRecord` (blockers and save), `Zakat::CalculationsController`
  (history with CSV export, annual report, print view with the `print`
  layout, PDF, save, delete), `Zakat::HistoryCsv`, `Zakat::ReportPdf`.
  `Zakat::Calculation` reads its saved lines, steps and prices back.
- Calculation page: a yearly-record card with the save button (with
  confirmation) when allowed, else the reasons it is not yet.
- Annual report: summary with both calendars, steps, asset and debt
  breakdown (the same partial as the live calculation), prices and source,
  rules applied with schools and references, payments, comparison with the
  previous year (same currency only), disclaimer.
- Tests: `yearly_record_test.rb` (blockers, frozen record, next Hawl, later
  changes, advance payments both ways), `calculations_controller_test.rb`
  (blocked save, report contents, print layout, PDF text via pdf-reader, CSV,
  save once, delete keeps payments, isolation). Zakat suite: 201 runs, 0
  failures.

### 12. What-if simulator
- `Zakat::Simulation` (parses and bounds the inputs, then runs the existing
  calculator with overrides: line values, hypothetical items, prices, and
  each school's rules) and `Zakat::SimulationsController#show`.
- `/zakat/simulation`: real vs simulated figures with the change, the four
  schools side by side with the change versus the real figure, and the
  form (prices, a what-if value per item, up to ten hypothetical items).
- Tests: `simulation_test.rb` (no inputs, line value, hypothetical wealth
  and debt, prices and Nisab, four schools, invalid input, every table's row
  count and the profile and entry attributes unchanged after a simulation),
  `simulations_controller_test.rb`. Zakat suite: 207 runs, 0 failures.

### API `/api/v1/zakat`
- `Api::V1::Zakat::BaseController` (read scope, preview gate with a 403
  `feature_disabled`, 404 `zakat_not_set_up` before the member has a profile,
  writes need `read_write` and are refused for guests), and
  `SummariesController` (show; the same payload as the assistant's
  `get_zakat_summary`, without page links), `CalculationsController`
  (index, show with rules, breakdown, steps and prices),
  `PaymentsController` (index with pagination and a `calculation_id` filter,
  create; the yearly record is looked up on the caller's profile only, ids
  are validated as UUIDs) and `ManualAssetsController` (CRUD).
- Tests: `test/controllers/api/v1/zakat/*` (26 runs: auth, scopes, guests,
  preview off, not set up, validation, isolation from another member).
  Docs-only rswag spec `spec/requests/api/v1/zakat_spec.rb`, `Zakat*` schemas
  in `spec/swagger_helper.rb`, regenerated `docs/api/openapi.yaml` (only
  additions). `test/support/verify_api_endpoint_consistency.rb`: OK.

### Export and data reset
- `Family::DataExporter` writes `zakat.ndjson` (profiles without the
  calendar feed token, account settings, manual entries, yearly records,
  payments). Not in `all.ndjson`: the importer's preflight rejects unknown
  record types, which would make every new export fail to import.
- `Family::FinancialDataReset` deletes Zakat payments, yearly records,
  manual entries and account settings; each member's Zakat profile
  (settings) is kept, like other settings. Four new count keys
  (`zakat_*`), which the reset status API schema picks up automatically.
- Tests: exporter and reset tests extended; users API test (reset status
  counts) still passes.

### Final verification
- Guide: `docs/llm-guides/zakat.md`, linked from `docs/llm-guides/README.md`.
- See FINAL_REPORT.md for the full-suite result against the baseline,
  RuboCop, erb_lint, Brakeman, migration rollback and the production asset
  build.

## Decisions (continued)

- Tests on this machine run with `PARALLEL_WORKERS=4`: with 16 workers the
  fixture load exceeds Postgres' lock table (`out of shared memory`,
  `max_locks_per_transaction`), an environment limit, not a code failure.
- The test database credentials live only in `.env.local`, which Rails does
  not load in the test environment; test runs here export `POSTGRES_USER`
  and `POSTGRES_PASSWORD` from it for the command. No file was changed.
- `origin` on this machine is a personal fork; the team repository is the
  `team` remote (amro09/sure_hackarhon). The branch is pushed there.

## Alignment with the research (rulebook v2), 4 Dec 2026

Brings the feature in line with the research in `docs/zakat/research/`
(policy `ps_local_v1` is the methodology `palestine`). One commit per item.

- **P0.1 Rulebook v2.** `palestine` added, with Dar al-Ifta references and
  the scholar answers of 4 Dec 2026. A rule a methodology holds no position
  on (`nil`) is the member's choice: no silent default. Retired scholar
  choices: Nisab during the Hawl and receivables (now rules). Migration
  `20261205080000` widens the methodology constraints.
- **P0.2 Debts `currently_due`.** Palestine deducts only what is due and
  unpaid now, confirmed by the member (account setting or manual entry);
  the loan instalment or card statement is shown only as a suggestion. A
  debt with no confirmed amount is blocking missing information. Migration
  `20261205081000` adds `currently_due_amount` to two tables.
- **P0.3 Nisab continuity and status.** `HawlTracker#continuity` scans the
  Hawl day by day (ALG-HAWL-01 continuous, ALG-HAWL-02 start and end, where
  only a total of zero resets). Days before an account's first balance are
  unknown, never zero (start estimated). Missing daily metal prices use
  today's price and are flagged as an approximation. The Calculator returns
  a status (ALG-STATUS-01): missing information, below Nisab, Hawl not
  completed (Zakat 0 with a projection), due.
- **P0.4 Restricted funds and receivables.** Locked pensions are excluded
  until received under palestine; the four schools ask the member. Strong
  receivables follow the rule (annual or on receipt), doubtful and dead ones
  are excluded. Migration `20261205082000` allows `dead`.
- **P0.5 Separate Hawl labels.** Money younger than one year is labelled
  (not yet due, advance payment, or included under palestine's join-Hawl).
- **P0.6 Rulings document.** `docs/zakat/rulings.md` with the Palestinian
  column.
- **P0.7 Golden tests.** `test/models/zakat/golden_scenarios_test.rb`: G01,
  G02, G04, G05, G06, G10, G12, G13, G22, G24, G25, G26, G26b, G27, G27b and
  the addendum point-9 table, for every methodology. Documented differences:
  Maliki debts are deducted in full (the surplus offset is only a note), and
  the schools ask about a locked pension.
- **P1.** Research copied into `docs/zakat/research/` and linked from the
  guide. The dashboard has a "Sources and assumptions" disclosure linking the
  rule references in the calculation.

Changed tests (none weakened): the calculator's "member's choice" test uses
minors' accounts now that receivables are a ruling; the assistant tools test
expects the shorter list of open questions.

Known gaps after this round:
- The what-if simulator's hypothetical debts have no "due now" amount, so
  under palestine a simulated debt shows as missing information.
- The API summary (`/api/v1/zakat/summary`) does not return the new status
  or the projection yet; the web pages and the assistant do.

## Crypto (5 Dec 2026)

The spec is `research/crypto/SURE_CRYPTO_ZAKAT_IMPLEMENTATION_v1.1.md`, with its sources (CR02–CR11) in `research/crypto/SURE_CRYPTO_ZAKAT_SOURCES_v1.1.md`. The design, evidence matrix, security notes and gaps are in [CRYPTO.md](CRYPTO.md). The demo is in [CRYPTO_JUDGE_DEMO.md](CRYPTO_JUDGE_DEMO.md).

### Decisions

These were made before the work started and are not reopened.

- **Spec v1.1 wins** over any older text.
  - There is one crypto policy, `crypto_nzf_draft_v1` (CR02), with `approval_status: draft` and `approved_by`/`approved_at` null. No approval data was invented.
  - There is no Palestinian crypto path, and no CR01 in the crypto section.
- **Production mode (the default):** crypto never produces a final obligation.
  - Eligible crypto lines are REQUIRES_REVIEW.
  - The assessment has `zakat_due` null (never zero for unknown), with `known_subtotal` and, when computable, `conditional_estimate`.
- **Demo mode** is a per-profile switch, "Contemporary estimate (NZF draft, not approved)".
  - CZ01/CZ02 holdings flow into the existing engine under the member's own methodology, Nisab basis, Hawl and debt rules.
  - Every crypto figure is labelled "conditional estimate under a draft policy; not a ruling on permissibility".
  - The page says that this mixes NZF's classification with the member's own Nisab basis.
  - No Nisab, Hawl or debt rule changed.
- **Changed default:** a Crypto account used to count at market value.
  - While crypto handling is on (`ZAKAT_CRYPTO_ENABLED`, default true), it is a REQUIRES_REVIEW line (CZ13, coin unknown) in both modes.
  - It is also no longer counted in the Hawl continuity scan.
  - With the flag off, the old behaviour returns (tested).
- **Prices:**
  - There is no new provider. A manual unit price is used, with its date and source.
  - A price after the valuation date, more than 7 days before it, or missing gives NEEDS_DATA. Today's price is never substituted.
  - Real-provider verification is BLOCKED (see below).
- **Allowlist:** `config/zakat/crypto_assets.yml`, keyed by asset id (`bitcoin`, `litecoin`, as CR02 names them), not by ticker. Everything else is REQUIRES_REVIEW.
- **Language:** English only. All strings are in `config/locales/views/zakat/en.yml`, the UI uses DS components, and money is privacy-sensitive.
- **Duplicates:** a holding is identified by profile + asset id + wallet/exchange (`holding_ref`), not by ticker. The same coin in two wallets is two holdings; the same coin in the same wallet is refused (T13).
- **Rounding:** with a stored 4-decimal gold price of 117.6471 ILS/g, the Nisab is 10,000.0035, not 10,000. The tests and the demo pass the exact price, 10,000 / 85, as a price override, so the real engine is exercised at exactly 10,000.

### Results (5 Dec 2026, worktree of `feature/smart-zakat` at a6d9dd07e)

```
PARALLEL_WORKERS=4 bin/rails test test/models/zakat test/controllers/zakat test/controllers/zakat_controller_test.rb \
  test/controllers/api/v1/zakat test/models/assistant/function/zakat_tools_test.rb \
  test/mailers/zakat_mailer_test.rb test/jobs/zakat_reminders_job_test.rb
```

**Zakat suite (after P1):** 355 runs, 76,534 assertions, 0 failures, 0 errors, 0 skips. After P0 it was 340 runs, 75,526 assertions. Before the crypto work it was 308 runs on the team branch tip ab419601e plus the classifier tests.

**The 47 crypto tests (179 assertions, all pass):**
- `crypto_classifier_test.rb`: 15;
- `crypto_calculator_test.rb`: 23;
- `crypto_demo_test.rb`: 2;
- `crypto_holdings_controller_test.rb`: 7 (8 after the calculation-page test).

**P1 tests:**
- `crypto_property_test.rb`: 8 seeded properties, 60 trials each (980 assertions); replay with `ZAKAT_PROPERTY_SEED`;
- `crypto_simulation_test.rb`: 6 (buy, production buy, allowlist only, sale, price change, flag off).

**Other checks:**
- RuboCop on every changed Ruby file: no offenses.
- erb_lint on the changed views: no errors.
- `db:migrate`, then `db:rollback`, then `db:migrate`: clean. Rollback deletes crypto rows, because the old checks cannot hold them.

## Blocked

- **Real crypto price provider verification.** There is no crypto price provider in the app (Frankfurter has none), none was added today, and no real quote was fetched. Crypto valuation was tested only with synthetic manual prices.
- **Production approval of `crypto_nzf_draft_v1`.** The v1.1 §10 questions need a signed reviewer: the policy itself, its Nisab basis and its Hawl and debt integration, the currency-like list, Maliki trade tokens, stablecoins, and locked balances. Until then, production mode shows no final crypto amount.
