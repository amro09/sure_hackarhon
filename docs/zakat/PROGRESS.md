# Smart Zakat: progress log

Branch: `feature/smart-zakat`. Task: [TASK.md](TASK.md).

## Status

| Step | State | Commit |
|---|---|---|
| 0. Task + rulebook committed | done | b6c37011c |
| Baseline test run | done | (no commit) |
| 1. Foundation | done | see git log |
| 2. Automatic financial data integration | not started | |
| 3. Asset management | not started | |
| 4. Liabilities and debt management | not started | |
| 5. Calculation engine + breakdown | not started | |
| 6. Live Nisab and market valuation | not started | |
| 7. Hijri calendar and Hawl tracking | not started | |
| 8. AI Zakat assistant | not started | |
| 9. Smart notifications | not started | |
| 10. Payments and tracking | not started | |
| 11. Reports and history | not started | |
| 12. What-if simulator | not started | |
| API `/api/v1/zakat` | not started | |
| Final verification, guide, push, report | not started | |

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
- Unverified questions (minor's wealth such as UTMA/UGMA/529 accounts, Nisab
  for the whole Hawl vs start and end only, money owed to the user under each
  school, valuing trade goods in gold vs silver, paying Zakat in advance) are
  not coded as rulings. Where they matter, they appear only as plain user
  choices labelled "not covered by the rulebook; decide with your scholar".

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

## Blocked

Nothing yet.
