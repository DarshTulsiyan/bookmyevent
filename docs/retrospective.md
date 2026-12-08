# Sprint retrospectives

The retrospective is the final event of each sprint, after its Sprint Review. We inspect people, interactions, process, tools, and the Definition of Done, then choose improvements for the next Sprint Backlog.

These observations are reconstructed from the implementation history on 7 December 2026. Actual meeting dates, attendance, discussion notes, and agreed action owners must come from team records. Suggested actions below are proposals, not historical commitments.

## Sprint 1

**What went well:** We integrated login, events, tiers, public browsing, moderation, booking, and sold-out behavior through feature PRs. Models, requests, and acceptance scenarios cover the core workflows.

**Problems and responses:** Booking needed transactional capacity checks to avoid partial bookings and overselling. Pessimistic locking was implemented; concurrency specs provide technical evidence. The planning document and later backlog drifted in story IDs and points, making scope harder to follow.

**People and collaboration:** Separate owners and PRs show shared development. They do not establish pairing sessions, balanced workload, or review attendance; add original collaboration notes if available.

**Proposed improvement for Sprint 2:** Split external integrations into setup, implementation, failure tests, and hosted verification tasks. Keep one story/estimate reference and link changes from planning and review.

## Sprint 2

**What went well:** Pricing and checkout build on reservations, captured booking prices, and signed webhook processing. QR check-in, cancellation/refunds, waitlist, and sales reporting extend the user journey. ADRs explain the major design choices.

**Problems and responses:** Render configuration and broadcasts needed follow-up changes. PostgreSQL-backed production broadcasts were added in `8f75248`. Cancellation/waitlist work needed additional request, helper, and acceptance coverage before integration. Payment requires consistent sandbox credentials and destination signing configuration.

**Tools and Definition of Done:** SimpleCov is configured for RSpec and Cucumber. This is not evidence that either suite independently achieved 90%. GitHub Actions currently runs lint and security scans, not automated RSpec/Cucumber runs. Dated quality reports and production verification must accompany any acceptance claim.

**Proposed improvement for the next sprint:** Capture release evidence per story, test the hosted payment/live-update flows, and retain daily board snapshots instead of reconstructing progress from merges.

## Proposed actions for team agreement

| Action | Proposed owner | Target | Success measure | Backlog link / agreement |
|---|---|---|---|---|
| Split integration work into tasks of one day or less | Each story owner | Next planning | Each selected story has implementation, UI, test, review, and release tasks | Task breakdown added in sprint_backlogs.md; original agreement not recorded |
| Keep story IDs, scope, and estimates aligned | Team member maintaining the backlog, to be assigned | Next planning and review | Backlog, stories, and sprint totals agree | Documentation corrected; tracker link needed |
| Record separate and combined coverage plus lint/deploy results | Release owner, to be assigned | Next release | All Definition of Done gates have dated evidence | Add a tracker task after agreement |
| Retain daily meeting/board evidence | Facilitator and all developers, to be confirmed | Every working day of next sprint | Daily records include next action, attendance, and board link | Add a recurring tracker task after agreement |

For each actual retrospective, add date/time/location, attendees, the problems discussed, the selected highest-impact changes, their agreed owners, and links showing those changes added to the next Sprint Backlog. Do not treat all proposals as agreed work.
