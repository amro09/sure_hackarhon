# Working with the Smart Zakat feature

Reference for changes to Smart Zakat: a preview-gated, per-member estimate of
Zakat on the wealth a member owns, under the methodology they choose. Covers
the data model, the rulebook, the surfaces that read it, the invariants that
must hold, and the gotchas worth knowing before you touch the code.

The feature's own working notes (decisions taken while building it, per
feature) are in `docs/zakat/PROGRESS.md`; the original brief is
`docs/zakat/TASK.md`.

## Research and sources

The research the rulebook and the calculator follow is in
`docs/zakat/research/` (a copy; the rulebook stays the only source of
rulings in code):

- Read first: [computational master spec](../zakat/research/ZAKAT_COMPUTATIONAL_MASTER_SPEC.md),
  [policy matrix](../zakat/research/ZAKAT_POLICY_MATRIX.md).
- For coding: [calculation algorithms](../zakat/research/ZAKAT_CALCULATION_ALGORITHMS.md)
  (ALG-HAWL-01/02, ALG-STATUS-01), [data requirements in Sure](../zakat/research/ZAKAT_SURE_DATA_REQUIREMENTS.md).
- Gaps and readiness: [policy gaps](../zakat/research/ZAKAT_POLICY_GAPS.md),
  [implementation readiness](../zakat/research/ZAKAT_IMPLEMENTATION_READINESS.md).
- Sources: [master reference v0.7](../zakat/research/ZAKAT_MASTER_REFERENCE_v0.7.md),
  [comparative research](../zakat/research/ZAKAT_COMPARATIVE_RESEARCH.md),
  [scholar answers of 4 Dec 2026](../zakat/research/SCHOLAR_ANSWERS_2026-12-04.md),
  [evidence register](../zakat/research/EVIDENCE_REGISTER.md).
- The team's summary of the rulings per methodology: `docs/zakat/rulings.md`.

The research's policy `ps_local_v1` is the methodology `palestine` here.

## Principles (load-bearing)

1. **The rulebook is the only source of rulings.** `config/zakat/rulebook.yml`
   holds every constant (Nisab weights, rate, Hawl), every disputed rule with
   the position of each school, and every reference. The calculator, the UI
   and the assistant read it through `Zakat::Rulebook`. Never hard-code a
   ruling, a school position or a reference anywhere else. Add a rule only
   with a reference that states it.
2. **Unverified questions are not rulings.** Questions the rulebook does not
   cover (`Zakat.open_scholar_choices`: minors' accounts, valuing trade goods,
   paying in advance) are plain member choices, labelled "not covered by the
   rulebook; decide with your scholar". A rule where a methodology holds no
   position (rulebook v2: restricted funds for the four schools) is the
   member's choice too, and stays missing information until made.
3. **Nothing is assumed Zakatable.** Homes and vehicles are excluded by
   default, commercial property and "other assets" need the member's
   classification, retirement and restricted accounts count only once the
   member chooses Include or Exclude. App defaults (shares and crypto at
   market value) are labelled as app defaults, never as rulings.
4. **No religious approval is claimed.** Dashboard, calculator, reports, the
   email and the assistant carry the disclaimer (`zakat.shared.disclaimer`).
5. **Per member, never per family.** Everything is scoped through
   `Current.user` (web) or the API caller and `Account.accessible_by(user)`.
   Zakat figures never appear in family-wide surfaces such as Insights.
6. **A missing price is missing.** No metal price means the Nisab and the
   estimate are `nil`, never zero and never a 1:1 conversion; a yearly record
   cannot be saved without both prices.

## Architecture overview

```text
ZakatController#show (dashboard)
  → Zakat::Dashboard(profile)
      → profile.hawl_tracker            (Zakat::HawlTracker)
      → Zakat::AssetCollector           (accounts by share + manual entries → items)
      → Zakat::Calculator(...).result   (lines, pools, steps, missing, due)
      → Zakat::Reminders                (in-app alerts, same as the emails)

Zakat::Calculator
  → profile.resolved_rules             (Zakat::Rulebook#resolve: preset or custom)
  → profile.metal_prices               (Zakat::MetalPrices: live → manual → missing)
  → Zakat::DebtDeduction               (debt_deduction rule → liability lines)
  → Zakat::BreakdownLine per item      (included?, amount, rule, reason)

Zakat::CalculationsController#create
  → Zakat::YearlyRecord(profile).save! → frozen Zakat::Calculation snapshot

Zakat::SimulationsController#show (GET only, writes nothing)
  → Zakat::Simulation → Zakat::Calculator(overrides: ...) per school

ZakatRemindersJob (config/schedule.yml, daily 08:00)
  → Zakat::Reminders#deliver → ZakatMailer#reminder (once per key, notification_log)

Assistant::Function::GetZakatSummary / GetZakatRulings / GetZakatClassificationHelp
  (Assistant::PREVIEW_FUNCTION_CLASSES; chat and MCP)

Api::V1::Zakat::* (/api/v1/zakat/...)
  → the caller's own profile only; summary reuses GetZakatSummary
```

## Key files

Rulebook and domain (`app/models/zakat/`, POROs unless noted):

- `config/zakat/rulebook.yml` — constants, rules with school positions and
  options, references. Versioned (`version:`); the version is stored on every
  saved yearly record.
- `app/models/zakat.rb` — module, table prefix, methodologies, Nisab bases,
  `SCHOLAR_CHOICES`, `rule_source_label`.
- `rulebook.rb` — loads and validates the YAML; `resolve`, `options_for`,
  `schools_holding`, `contemporary?`, references per rule.
- `hijri_date.rb` — tabular (arithmetic) Islamic calendar, civil epoch
  (JDN 1948440). Can differ by a day or two from moon sighting or Umm
  al-Qura; the UI says so.
- `rate_fallback.rb` — every Zakat rate lookup: the configured provider
  through `ExchangeRate.find_or_fetch_rate`, then, when the newest rate is
  `FALLBACK_AFTER` (2 days) old, a keyless fallback with a short timeout
  (Frankfurter, currency pairs only; never the configured provider itself).
  A fallback rate is stored like `find_or_fetch_rate` stores one. No provider
  quotes XAU/XAG, so metals have no fallback. The rest of Sure is untouched.
- `metal_prices.rb` — XAU/XAG per troy ounce via `Zakat::RateFallback`,
  converted per gram and labelled with the provider that gave it; manual
  fallback; simulation overrides.
- `asset_collector.rb` — accessible accounts scaled by the member's share
  (a negative balance counts as zero), converted with `Zakat::RateFallback`
  (a missing rate is missing information), plus manual entries; maps account
  types and subtypes to categories.
- `calculator.rb` — applies the rules line by line; returns `Result`.
- `debt_deduction.rb`, `breakdown_line.rb` — debt rule and line value object.
- `hawl_tracker.rb` — Hawl start/end, status, days left and elapsed, balance
  series vs Nisab, suggested start date (an estimate, applied only on click).
  `effective(continuity)` counts from the continuity scan's new start after a
  break, for the day counter (`zakat/shared/_hawl_counter`) only.
- `reminders.rb` — due soon, Hawl complete, Nisab crossing, missing
  information, unpaid; one digest email per member per day at most.
- `yearly_record.rb` — blockers and save of a frozen `Calculation`.
- `simulation.rb` — parses and bounds what-if inputs; compares four schools.
- `history_csv.rb`, `report_pdf.rb` — CSV history and Prawn PDF report.
- Records (ActiveRecord): `profile.rb`, `account_setting.rb`,
  `manual_asset.rb`, `calculation.rb`, `payment.rb`.

Controllers / routes (all `include ZakatScoped` → `require_preview_features!`):

- `app/controllers/zakat_controller.rb` — dashboard.
- `app/controllers/zakat/*` — profiles (settings), assets, account_settings,
  manual_assets, calculators, hawls, calendar_feeds (+ sessionless
  `zakat_feed/:token` ICS), payments, calculations (history, report, print,
  PDF, CSV, save, delete), simulations.
- `app/controllers/api/v1/zakat/*` — summary, calculations (read),
  payments (index/create), manual_assets (CRUD).
- `config/routes.rb` — `resource :zakat` + `namespace :zakat`, the
  `zakat_feed/:token` route, and `namespace :zakat` inside `api/v1`.

Views and UI:

- `app/views/zakat/**` — pages; `zakat/shared/*` holds the disclaimer, the
  page header (with "Ask the assistant") and the breakdown partial reused by
  the calculator and the annual report.
- `app/helpers/zakat_helper.rb`; `ApplicationHelper#zakat_nav_item`
  (desktop-only rail entry, preview-gated); `app/views/plans/_zakat_card.html.erb`
  (mobile entry on the Plan hub).
- Charts reuse the existing `multi-series-chart` Stimulus controller; field
  toggling in the manual entry form reuses `frequency-fields`. The settings
  form has one small controller, `zakat-settings`: it shows only the rules
  the selected methodology leaves to the member (a hidden rule's field is
  disabled, so it never submits a blank) and opens "Advanced settings" for
  Custom or from a missing price's link. The server renders the same state,
  so the form works without JS.
- Strings: `config/locales/views/zakat/en.yml`, model errors in
  `config/locales/models/zakat/en.yml`, mailer in
  `config/locales/mailers/zakat_mailer/en.yml`.

Other extension points touched (additive): `Assistant::PREVIEW_FUNCTION_CLASSES`,
`ChatsController` / `chats/new` (`?topic=zakat` starter question),
`config/schedule.yml`, `User has_one :zakat_profile`, `Family has_many
:zakat_profiles`, `Family::DataExporter` (`zakat.ndjson`),
`Family::FinancialDataReset` (four `zakat_*` count keys).

## Data model

Migration `db/migrate/20261204120000_create_zakat_tables.rb` adds five tables
and changes none. UUID keys, `decimal(19,4)` money beside a currency column,
check constraints mirroring the model validations.

| Table | Purpose | Notes |
|---|---|---|
| `zakat_profiles` | One per user: methodology, custom base + `rule_overrides`, Nisab basis, currency, Hawl start, manual prices, scholar choices, reminder preferences, `notification_log`, `calendar_feed_token` | `user_id` unique; cascades with user and family |
| `zakat_account_settings` | Per profile and account: treatment (auto/include/exclude), intent, `ownership_ratio`, `due_within_year_amount` | Unique (profile, account); cascades with the account |
| `zakat_manual_assets` | Hand-entered wealth and debts (11 kinds), metal weight/purity, usage, collectability | Fields that do not apply to a kind are cleared on save |
| `zakat_calculations` | Frozen yearly record: Hawl dates, Hijri label, methodology, resolved rules, rulebook version, prices and source, totals, due, every line (`breakdown`), `steps` | Unique (profile, `hawl_end_on`); the price snapshot is the first entry of `steps` |
| `zakat_payments` | Record-only payments: amount, currency, date, beneficiary, Qur'an 9:60 category, optional yearly record and transaction | `transaction_id` unique; nullified when the transaction or record goes |

### Ownership shares

An explicit `ownership_ratio` is a claim. The owner's default share is 100%
minus every other member's claims; a member an account is shared with counts
0% until they claim a share. Claims across all profiles on one account are
capped at 100%, checked under a row lock on the account. This prevents double
counting in families that share every account.

### Hawl

The next Hawl starts where the last saved yearly record ended, else on the
member's start date. It ends on the same Hijri day and month one Hijri year
later (day 30 becomes 29 in a 29-day month). Whether wealth must stay above
Nisab for the whole Hawl is a member choice; a dip is only an alert, never a
reset applied for them.

## Invariants (do not break)

- Every query reaches Zakat data through the member's profile
  (`Current.user.zakat_profile`, or the API caller's). Never look a profile,
  entry, record or payment up by family or by bare id.
- A saved `Zakat::Calculation` is never recomputed or edited; later changes to
  accounts, prices or settings do not touch it. Payments outlive a deleted
  record (nullified).
- The calculator and the simulator never write. The simulator is a GET.
- Reminder emails carry no amounts; each reminder is sent once (keyed in
  `notification_log["sent"]`, pruned after two years).
- The calendar feed token is a credential: never export or log it.
- Any new ruling goes into the rulebook with its reference, gets an i18n
  title and option labels under `zakat.rules.<rule>`, and is covered by
  `test/models/zakat/rulebook_test.rb` and a calculator scenario.

## API

`/api/v1/zakat/summary` (GET), `/calculations` (GET index/show),
`/payments` (GET index with `calculation_id` filter and pagination, POST),
`/manual_assets` (GET index/show, POST, PATCH, DELETE). Read scope for
reads, `read_write` and non-guest for writes; 403 `feature_disabled` without
preview features; 404 `zakat_not_set_up` before the member has a profile.
Schemas `Zakat*` in `spec/swagger_helper.rb`; docs in `docs/api/openapi.yaml`.

## Testing

- Models and POROs: `test/models/zakat/*` (calculator scenarios computed by
  hand per school, Hijri round-trips and reference dates, collector, debts,
  Hawl, reminders, simulation leaves every table unchanged).
- Controllers: `test/controllers/zakat/*`, `test/controllers/zakat_controller_test.rb`,
  `test/controllers/api/v1/zakat/*` (gate, isolation between members, scopes,
  guests).
- Assistant: `test/models/assistant/function/zakat_tools_test.rb`; mailer and
  job: `test/mailers/zakat_mailer_test.rb`, `test/jobs/zakat_reminders_job_test.rb`.
- Golden scenarios: `test/models/zakat/golden_scenarios_test.rb` ports the
  research's golden cases (policy `ps_local_v1` runs as `palestine`) and the
  addendum table, for every methodology. Where the app differs by a
  documented approximation, the test checks the app's result and says why.
- Run `bin/rails test test/models/zakat test/controllers/zakat test/controllers/api/v1/zakat`
  while working. On a machine with a small Postgres lock table, use
  `PARALLEL_WORKERS=4`.

## Gotchas

- Inside `Api::V1::Zakat::*` the constant `Zakat` is the API namespace; the
  controllers use compact class definitions so `Zakat::Profile` still
  resolves to the model. Keep that style there.
- `Zakat::RateFallback#find` returns nil without a rate; the collector and
  the Hawl tracker report missing information. Never turn it into a 1:1
  conversion. In tests the configured provider is usually Frankfurter, so no
  fallback runs unless `ExchangeRate.provider_name` is stubbed.
- The schema dump from newer Postgres versions reorders one `entries` index
  and rewrites one `push_deliveries` check; do not commit those unrelated
  lines with a Zakat change.
- The Prawn PDF uses built-in Helvetica (Windows-1252 only); characters
  outside it, such as Arabic reference titles, are replaced and the PDF points
  to the print view, which shows them.
- Removing the preview gate later: follow
  `docs/llm-guides/gating-a-preview-feature.md` (nav helper, Plan card,
  `ZakatScoped`, `PREVIEW_FUNCTION_CLASSES`, the reminders job filter and the
  API base controller).
