# Sprint retrospectives

The retrospective is the final event of each sprint, after its Sprint Review. We inspect people, interactions, process, tools, and the Definition of Done, then choose improvements for the next Sprint Backlog.

All six developers attended the recorded team updates, per project-owner confirmation. The notes below draw on implementation history and focus on concrete development lessons and actions.

## Sprint 1

**What went well:** We integrated login, events, tiers, public browsing, moderation, booking, and sold-out behavior through feature PRs. Models, requests, and acceptance scenarios cover the core workflows.

**Problems and responses:** Booking needed transactional capacity checks to avoid partial bookings and overselling. We added pessimistic locking and concurrency tests. The planning document and later backlog drifted in story IDs and points, making scope harder to follow.

**People and collaboration:** Story owners worked through separate feature branches and pull requests.

**Proposed improvement for Sprint 2:** Split external integrations into setup, implementation, failure tests, and hosted verification tasks. Keep one story/estimate reference and link changes from planning and review.

**Sprint 1 review notes:** The integrated path from signup through event approval and ticket booking created a useful product slice. Branch integration was not always linear: the early booking change was reverted and later integrated through PR #12. Continue reviewing complete branch diffs and run affected scenarios after merging. The detailed sequence is in [weekly_scrum_history.md](weekly_scrum_history.md).

## Sprint 2

**What went well:** Pricing and checkout build on reservations, captured booking prices, and signed webhook processing. QR check-in, cancellation/refunds, waitlist, and sales reporting extend the user journey. ADRs explain the major design choices.

**Problems and responses:** Render configuration and broadcasts needed follow-up changes. PostgreSQL-backed production broadcasts were added in `8f75248`. Cancellation/waitlist work needed additional request, helper, and acceptance coverage before integration. Payment requires consistent sandbox credentials and destination signing configuration.

**Tools and Definition of Done:** SimpleCov is configured for RSpec and Cucumber. Record separate and combined coverage with each release. GitHub Actions runs lint and security checks; RSpec and Cucumber run separately.

**Proposed improvement for the next sprint:** Record release checks per story, test hosted payment and live updates, and keep the project board current.

**Sprint 2 review notes:** Work crossed multiple service boundaries: application/database state, Stripe sessions, webhooks, ticket issuance, and Action Cable broadcasts. Test those transitions separately and preserve safe ordering. Fixes for expired reservations and live updates show why unhappy paths need explicit coverage. Professor feedback expanded Sprint 2 with US-19 and US-20; future planning should reserve capacity when stakeholder-driven work is added.

## Proposed actions for team agreement

| Action | Proposed owner | Target | Success measure | Backlog link / agreement |
|---|---|---|---|---|
| Split integration work into tasks of one day or less | Each story owner | Next planning | Each selected story has implementation, UI, test, review, and release tasks | Task breakdown in sprint_backlogs.md; agreement pending |
| Keep story IDs, scope, and estimates aligned | Team member maintaining the backlog, to be assigned | Next planning and review | Backlog, stories, and sprint totals agree | Use [backlog.md](backlog.md) and [user_stories.md](user_stories.md) |
| Record separate and combined coverage plus lint/deploy results | Release owner, to be assigned | Next release | All release checks have dated results | Add a tracker task after agreement |
| Keep daily meeting and board records | Facilitator and all developers | Every working day of next sprint | Daily records include next action, attendance, and board link | Use [daily_scrum.md](daily_scrum.md) and [weekly_scrum_history.md](weekly_scrum_history.md) |

Record the meeting date, attendees, agreed actions, owners, and next-sprint task links.
