# Zakat — Regression Test Results

Date: 2026-12-05. Branch `fix/zakat-verification-repairs` (final commit: see `git log`). Environment: WSL Ubuntu, Ruby via rbenv, PostgreSQL test databases, Rails 8.1.

## 1. Rails suites

The suites run were:

- `test/models/zakat`, `test/controllers/zakat`, `test/controllers/zakat_controller_test.rb`;
- `test/controllers/api/v1/zakat`;
- `test/models/assistant/function/zakat_tools_test.rb`;
- `test/mailers/zakat_mailer_test.rb`, `test/jobs/zakat_reminders_job_test.rb`.

| Run | Runs | Assertions | Failures | Errors | Skips |
|---|---|---|---|---|---|
| Baseline b0d61ccb6 (start of the round) | 230 | — | 0 | 0 | 0 |
| **Final working tree** | **293** | 75,197 | **0** | **0** | **0** |

New tests:

- `verification_regressions_test.rb`: 25 tests;
- `rate_import_test.rb`: 4 tests.

Existing tests were updated to the new result contract, never weakened. Each change asserts the stricter contract, for example `zakat_due` nil plus the projected amount.

## 2. App mutation testing (does the suite catch re-introduced defects?)

Mutants: `7_Mathematical_Verification/mutation/app_mutants_repaired.py`, run on a clean worktree at 843da40be. The UI-label and backfill-count commits that followed touch no mutated line.

| Run | Result | Valid? |
|---|---|---|
| 1st (before the clock fix) | 49/49 "killed" | **No.** Many mutants failed the same ~22 tests. A no-op control failed 21 tests on clean code: the scenario tests hard-coded 2026-12-04 as "today", and the clock passed midnight UTC during the run. Discarded |
| 2nd (clock frozen) | 47/49. R-F08 and R-H03 survived | Yes |
| 3rd (two stronger tests; F-APP-13 mutant and control added) | **50/50 killed; CTRL-NOOP survived (`control_valid: true`)**, 1,658 s | **Yes: final** |

The 50 mutants:

- the 36 spec mutants M01–M36, including the six the spec named: M01, M11, M14, M22, M23, M33;
- R-F01..R-F10 (except R-F05), R-F13;
- R-H01, R-H02a, R-H02b, R-H03.

Each one re-introduces one finding.

## 3. Independent checks

| Check | Result |
|---|---|
| App vs oracle differential (69 scenario × school cases, daily stored prices) | 64 match, 5 expected differences, **0 unexpected** (before repair: 43 / 24 / 2) |
| Hybrid end-to-end, real prices plus a synthetic household | 2 runs, 30 assessments, 42 assertions, 0 failures; recalculation equivalence for all 5 schools |
| Mathematical cases | 205 generated, 204 executed (1 crypto unresolved); the oracle passes 198/198 checks; the reference fails 14 |
| Adversarial scenarios (incl. SCN-13, real-price R/S/T/U) | 100 scenarios, 500 evaluations, 418 hand-checked, the oracle matches 417 (ADV-K03, the known two-run ordering) |
| Property trials | 33,594 executed across 28 properties; 20 invariants pass, 0 fail |
| Oracle self-mutation | 31/34 killed; 3 equivalent (`ZAKAT_ORACLE_MUTATION_REPORT.md`) |
| Combinatorial disagreements | 64 adjudicated: 56 ORACLE_CORRECT, 8 SPEC_AMBIGUITY (C-26) |
| Oracle unit tests | 3/3 pass |

## 4. Counts, as the spec requests

| | Generated | Executed | Passed | Failed | Skipped | Blocked |
|---|---|---|---|---|---|---|
| Rails Zakat tests | 293 | 293 | 293 | 0 | 0 | 0 |
| Hybrid assessments | 30 | 30 | 30 | 0 | 0 | 0 |
| Math cases (oracle checks) | 205 | 204 | 198 oracle checks pass (190 cases pass overall; the 14 failures are all the reference's) | 14 (reference) | 0 | 1 (crypto) |
| Adversarial evaluations | 500 | 500 | 417/418 hand matches | 1 (ADV-K03, known) | 0 | 0 |
| Property trials | 45,360 planned | 33,594 | all invariants | 0 | 11,766 not run (scale 1.0 cap) | 0 |
| App mutants | 50 (+1 control) | 51 | 50 killed | 0 survived | 0 | 0 |
| Oracle mutants | 34 | 34 | 31 killed | 3 equivalent | 0 | 0 |
| Bank sandbox requests | 0 | 0 | — | — | — | all (BANK-01) |
