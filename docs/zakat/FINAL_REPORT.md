# Smart Zakat: final report

Branch `feature/smart-zakat` in the team repository (amro09/sure_hackarhon),
based on `fc0565524` (upstream `main`). Task: [TASK.md](TASK.md); working log
and every decision: [PROGRESS.md](PROGRESS.md); developer guide:
[docs/llm-guides/zakat.md](../llm-guides/zakat.md).

The app gives an estimate under the member's chosen settings, is not a
fatwa, and claims no religious approval.

## Features

| # | Feature | State | Commit |
|---|---|---|---|
| 1 | Foundation: rulebook in `config/zakat`, migration, models, Hijri calendar, metal prices, preview gate, nav, empty states | done | 07e2ce87a |
| 2 | Automatic financial data integration (shares, claims, missing information) | done | 7b727ab34 |
| 3 | Asset management (every manual kind, metals by weight) | done | 01de8c1ef |
| 4 | Liabilities and debt deduction (full / due within a year / none) | done | 9a2ebf9de |
| 5 | Calculation engine with a line-by-line breakdown, reasons and references | done | 90f0197f5 |
| 6 | Live Nisab with source and date, manual fallback, multiple currencies | done | 44ab0371c |
| 7 | Hijri calendar and Hawl tracking, chart, suggested start, ICS feed | done | ca18435d8 |
| 8 | AI Zakat assistant (three read-only tools, "Ask the assistant") | done | 1d98aa575 |
| 9 | Smart notifications (daily job, email digest, in-app alerts) | done | 01e973ce9 |
| 10 | Payments and tracking (record only, optional transaction link) | done | f819efb00 |
| 11 | Reports and history (yearly records, annual report, print, PDF, CSV) | done | 5e37df829 |
| 12 | What-if simulator (values, hypotheticals, prices, four schools) | done | 9e8a269b4, 7145a74a5 |
| — | `/api/v1/zakat` endpoints with Minitest and rswag docs | done | 423a5b544 |
| — | Zakat data in family export and financial data reset | done | 10b8d0418 |
| — | Developer guide, progress log, this report | done | (this commit) |

Nothing is partly done or blocked.

## Database changes

Rulebook v2 (see PROGRESS.md, "Alignment with the research") adds three
migrations that change only Zakat tables and drop nothing:
`20261205080000` (allow `palestine` in the methodology constraints),
`20261205081000` (`currently_due_amount` on account settings and manual
entries) and `20261205082000` (allow `dead` receivables). Checked with
`db:rollback STEP=3` then `db:migrate`: reverts and re-applies cleanly.

The first migration, `20261204120000_create_zakat_tables`, adds five tables and
alters none: `zakat_profiles`, `zakat_account_settings`,
`zakat_manual_assets`, `zakat_calculations`, `zakat_payments` (UUID keys,
`decimal(19,4)` money with a currency column, check constraints, foreign keys
with cascade or nullify). Details in the guide's Data model section.

## Routes and APIs

Web (preview-gated): `/zakat` (dashboard), `/zakat/profile` (settings),
`/zakat/assets`, `/zakat/account_settings/:account_id`,
`/zakat/manual_assets`, `/zakat/calculator`, `/zakat/hawl`,
`/zakat/calendar_feed`, `/zakat/payments`, `/zakat/simulation`,
`/zakat/calculations` (history, CSV, report, print, PDF, save, delete), and
the sessionless ICS feed `/zakat_feed/:token`.

API: `GET /api/v1/zakat/summary`, `GET /api/v1/zakat/calculations`,
`GET /api/v1/zakat/calculations/:id`, `GET|POST /api/v1/zakat/payments`,
`GET|POST /api/v1/zakat/manual_assets`,
`GET|PATCH|DELETE /api/v1/zakat/manual_assets/:id`. Documented in
`docs/api/openapi.yaml`.

## Files

Since `fc0565524`: 120 files added (models, controllers, views, locales,
tests, docs, migration) and 24 existing files changed, each at an extension
point: `Gemfile`/`Gemfile.lock` (prawn, prawn-table), `app/models/{account,
family,user,assistant}.rb`, `app/models/family/{data_exporter,
financial_data_reset}.rb`, `app/helpers/application_helper.rb`,
`test/controllers/portfolios_controller_test.rb` (nav assumption, see
Verification),
`app/controllers/chats_controller.rb`, `app/views/{chats/new,
layouts/application,plans/show}.html.erb`, `config/routes.rb`,
`config/schedule.yml`, breadcrumbs/layout/plans locales, `db/schema.rb`,
`docs/api/openapi.yaml`, `spec/swagger_helper.rb`, and the exporter and
reset tests. `git diff --stat fc0565524 feature/smart-zakat` lists them.

## Verification

| Check | Result |
|---|---|
| Full suite, baseline (b6c37011c, before any Zakat code) | 20,275 runs, 0 failures, 0 errors, 9 skips |
| Full suite, this branch (`PARALLEL_WORKERS=4 bin/rails test`) | 20,496 runs (+221), 196,933 assertions, 1 failure, 8 errors, 9 skips |
| ↳ the 1 failure | `PortfoliosControllerTest` "every other nav item still renders in both bars" assumed Portfolio is the only desktop-only nav entry; Zakat is desktop-only by design (Plan hub card on mobile). Test updated to name both and to check Zakat stays off the mobile bar; it and the Plan and helper suites now pass (70 runs, 0 failures) |
| ↳ the 8 errors | `ReleaseNotesWorkflowTest`: `Errno::ENOENT - node`. Node.js is not installed in this WSL environment; the branch does not touch `test/workflows` or `.github`. Environment, not code |
| Zakat suites (models, controllers, API, assistant, mailer, job) | all pass |
| Rulebook v2 round (4 Dec 2026): Zakat suites incl. golden scenarios | 259 runs, 0 failures, 0 errors |
| RuboCop (whole repo) | 3,830 files, no offenses |
| erb_lint (every view the branch adds or changes) | no errors |
| Brakeman | 0 warnings, 0 errors |
| API consistency checker | OK |
| rswag (all request specs) | 518 examples, 0 failures; `openapi.yaml` regenerated, additions only |
| Migration | `20261204120000` up; `db:rollback` then `db:migrate` on the test database: reverts and re-applies cleanly |
| Production build `RAILS_ENV=production SECRET_KEY_BASE_DUMMY=1 bin/rails assets:precompile` | succeeds (438 files); generated `public/assets` removed, not committed |

## Known limitations

- Hijri dates use the tabular calendar; they can differ by a day or two from
  moon sighting or Umm al-Qura (said in the UI).
- Yearly records keep the figures of the day they are saved; balances have
  no reliable history for every account type.
- The Hawl chart and suggested start date are estimates from account
  balances only (manual entries have no history).
- The PDF uses built-in fonts; Arabic text (reference titles) is replaced in
  the PDF, and the print view shows it.
- English only; no Arabic UI or right-to-left layout.
- Zakat export is a backup file (`zakat.ndjson`); the importer does not
  restore it.
- Payments are records only: Sure has no gateway that pays a third party.
- Maliki debts are deducted in full; the research's surplus offset is shown
  as a note only (golden cases G12 and G13 test the app's result).
- The what-if simulator's hypothetical debts have no "due now" amount, and
  the API summary does not return the calculation status yet.

## Integrations that need credentials

- Metal prices: none required. XAU/XAG come through the existing exchange
  rate code (keyless Frankfurter fallback verified on 2026-12-04); a
  configured provider (for example Twelve Data) can replace it. Manual price
  per gram is the fallback.
- AI assistant: the app's existing LLM configuration and the member's AI
  switch.
- Reminder emails: the app's existing SMTP settings.

## Push

Pushed with `git push team feature/smart-zakat` (the `team` remote is
amro09/sure_hackarhon on this machine; `origin` is a personal fork). No
force-push, nothing pushed to `main`. `db/schema.rb` changes from the local
Postgres version's dump format are left out of every commit.
