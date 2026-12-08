# Professor's expectations and evidence checklist

Updated: 7 December 2026. This checklist follows the professor's supplied assessment requirements and the linked [2020 Scrum Guide](https://scrumguides.org/scrum-guide.html). The professor's explicit requirements for stakeholder attendance, burndown/burnup records, two sprints, and quality thresholds remain the assessment target.

## Code and accessories

| Requirement | Repository evidence | Remaining evidence or action |
|---|---|---|
| User stories | user_stories.md and issue links | Keep actual GitHub Project statuses and estimates aligned |
| Acceptance and unit tests | features/ and spec/; increments.md maps stories | Capture current full-suite results; resolve any acceptance-path gaps |
| Comments and commit messages | Code, Git history, ADRs | Reviewer should inspect relevant code/PRs; do not infer quality from file counts |
| Branches and PRs | Feature branch merges linked in burndown.md | Retain review discussions and approvals |
| Other documentation | README.md, design.md, user_guide.md, debug_pointers.md, adr/ | Confirm documentation against the deployed revision |

## Scrum events

| Requirement | Record | Evidence still needed |
|---|---|---|
| Planning starts each sprint; goal finalized; stories selected and split into tasks of one day or less | planning.md; sprint_backlogs.md | Actual dates, attendees, finalized goal/selection, tracker and communication links |
| Daily Scrum at the same time/place every working day, at most 15 minutes, all developers, next-day plan | daily_scrum.md | Actual recurring schedule, every working-day record, attendance, duration and actionable decisions |
| Review is penultimate; work presented to TA or instructor; Product Goal progress and backlog adaptation discussed | sprint_reviews.md | Original meeting date, stakeholder attendance, demo, feedback, and resulting decisions |
| Retrospective is last; inspect people/process/tools/Done; discuss successes/problems and add improvements to next sprint | retrospective.md | Actual discussion, agreed actions/owners, and next-sprint tracker links |

## Scrum artifacts

| Requirement | Record | Evidence still needed |
|---|---|---|
| Product Goal and ordered, emerging Product Backlog in tracker; updated at planning/review | backlog.md; user_stories.md | Actual GitHub Project URL, dated snapshots and scope decisions |
| Product daily remaining/completed story-point chart | burndown.md; burndown_data.csv | Reconstructed integration chart provided; original daily scope/accepted-point data and maintenance evidence needed |
| Sprint Goal, selected items, actionable delivery plan; updated at planning/Daily Scrum | planning.md; sprint_backlogs.md | Actual sprint dates, tracker task transitions and daily updates |
| At least two sprints with daily sprint charts | Two allocations and two integration charts | Confirm actual sprint calendars and accepted-work histories |
| Usable Increments demonstrated at review | increments.md | Release-specific quality/deployment reports and review evidence |
| Definition of Done: happy/sad acceptance tests; all tests pass; Cucumber, RSpec, combined coverage each at least 90%; zero scoped RuboCop offenses; production deployment | planning.md; increments.md | Independent verification results on each accepted revision |
| Velocity and timely delivery; at least one Increment per sprint, aim for one per developer | Story ownership and PR milestone table | Accepted completion dates and actual sprint boundaries; integration alone is insufficient |

## What this update establishes

The documentation now has consistent final scope, two sprint goals and task breakdowns, daily/review/retrospective record formats, integration charts with weekday data and traceable PR sources, test mapping, and a release evidence checklist.

It does not establish historical meeting attendance, stakeholder feedback, daily tracker maintenance, original estimate changes, passing quality thresholds, or production acceptance. These require actual records; documenting the format cannot retroactively satisfy timely activity requirements.

## Team follow-up before submission

1. Confirm actual sprint dates, planning/review/retrospective dates, and Daily Scrum schedule from the calendar/chat history.
2. Add the actual GitHub Project URL, original activity/snapshots, meeting links, attendance, and real stakeholder feedback.
3. Update the reporting windows and charts from that evidence, preserving the distinction between integrated and accepted stories.
4. Run the full quality checks and capture separate/combined coverage, lint, commit, deployment, and hosted smoke-check results.
5. Confirm happy and sad acceptance paths for every item, especially paid Checkout-to-webhook confirmation, QR check-in, recommendations, and interactive UI behavior. Any missing executable tests or CI changes require code work outside docs/.
6. Record agreed retrospective improvements as actual next-sprint tasks, and link them here.

Only docs/ was changed for this update. No GitHub tracker updates, meeting invitations, application changes, commits, or deployment actions are implied.
