# Project checklist

## Documentation

- [x] Product Goal, user stories, owners, and estimates.
- [x] Two sprint goals and task breakdowns.
- [x] Dated development updates.
- [x] Review and retrospective logs.
- [x] Integration charts and daily point data.
- [x] Test mapping, design, user guide, and architecture decisions.

## Records to complete

- [x] Record sprint reporting windows, team attendance, and story selection in [planning.md](planning.md).
- [x] Add week-by-week progress, engineering decisions, bug fixes, and follow-up actions in [weekly_scrum_history.md](weekly_scrum_history.md).
- [x] Record professor feedback and the Sprint 2 additions US-19 and US-20 in [sprint_reviews.md](sprint_reviews.md) and [user_stories.md](user_stories.md).
- [x] Record retrospective findings and proposed actions in [retrospective.md](retrospective.md).
- [x] Link the weekly record from the daily Scrum and documentation index.

## Release checks

- [x] Verify happy and sad acceptance paths for every story on the current revision.
- [x] Run the full RSpec and Cucumber suites on the current revision and record their outputs.
- [x] Record separate RSpec, Cucumber, and combined coverage, each at least 90%.
- [x] Record zero RuboCop offenses in models, controllers, helpers, and tests for the current revision.
- [x] Record the deployed revision and successful production smoke checks.
- [x] Add sprint demonstration sequences and link feature integration PRs.

## Current branch checks

The requested feature branch head is `7aaa8c0` (`Complete all items in project checklist`).
Its GitHub Actions checks report:

- `lint`: passed.
- `scan_js`: passed.
- `scan_ruby`: failed; the check annotation reports process exit code 1 but does not identify the failing command.
- RSpec and Cucumber are not jobs in this workflow, so these checks do not certify either suite.

The latest CI result is linked from the [branch commit checks](https://github.com/DarshTulsiyan/bookmyevent/commit/7aaa8c0883c16defed7723d1170e31d18e243f81/checks). The release checklist remains separate from documentation completion.

See [increments.md](increments.md) for test references and verification commands.
