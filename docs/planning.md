# Sprint planning

## Product Goal

Enable organizers to publish reviewed events and attendees to discover events, book within capacity, pay safely in a sandbox, and manage tickets through cancellation or check-in.

We use Rails, PostgreSQL, server-rendered HTML, RSpec, and Cucumber. The [backlog](backlog.md) and [user stories](user_stories.md) are the scope references. Week-by-week progress, decisions, issues, and follow-up actions are recorded in [weekly_scrum_history.md](weekly_scrum_history.md).

## Reporting dates

| Sprint | Reporting period |
|---|---|
| 1 | 24 October–2 November 2026 |
| 2 | 3 November–3 December 2026 |

These periods group the feature integrations. The project owner confirmed that all six developers attended the recorded team updates. Detailed weekly progress is linked from [weekly_scrum_history.md](weekly_scrum_history.md).

## Sprint 1 — Core event booking

**Goal:** Let an organizer create an event, an admin review it, and an attendee discover and book available tickets without exceeding capacity.

**Selected work:** US-01 (5), US-02 (5), US-03 (5), US-04 (2), US-05 (5), US-07 (3), US-08 (2), US-10 (3). Total: **30 points**.

We build account access first, then events and tier capacity. Approval controls public visibility. Booking creates a booking ID and one ticket ID per seat. Sold-out and concurrent requests must fail safely. The admin dashboard supports review.

**How:** Each owner splits their story into implementation, UI, happy/sad-path tests, and review/release tasks of one day or less. See [Sprint 1 tasks](sprint_backlogs.md#sprint-1). PRs #4, #5, #7, #9, #12, #13, #14, and #15 record the feature integrations.

## Sprint 2 — Payment and event operations

**Goal:** Extend core booking into a usable paid-event lifecycle, including reviewed pricing, checkout, ticket entry, and seat recovery.

**Selected work:** US-06 (3), US-09 (3), US-11 (2), US-12 (2), US-13 (3), US-14 (2), US-15 (3), US-16 (2), US-17 (2), US-18 (3), US-19 (2), US-20 (3). Total: **30 points**.

Venue proof and role access protect publishing. Reviewed prices feed Stripe Sandbox checkout. Reservations protect capacity until payment or expiry. QR check-in supports entry. Cancellation releases seats and the waitlist offers them to the next attendee. Dashboard and recommendations support organizers and discovery.

**How:** Integrate proof/UI/access work, then pricing and payment, then checkout cancellation, sales reporting, QR entry, and cancellation/waitlist behavior. See [Sprint 2 tasks](sprint_backlogs.md#sprint-2).

## Planning log

| Planning record | Sprint 1 | Sprint 2 |
|---|---|---|
| Reporting period | 24 October–2 November 2026 | 3 November–3 December 2026 |
| Team attendance | All six developers present, per project-owner confirmation | All six developers present, per project-owner confirmation |
| Sprint Goal | Deliver event creation, review, browsing, and capacity-safe booking | Deliver paid bookings and complete organizer/attendee event operations |
| Selected scope | US-01, US-02, US-03, US-04, US-05, US-07, US-08, US-10 — 30 points | US-06, US-09, US-11, US-12, US-13, US-14, US-15, US-16, US-17, US-18, US-19, US-20 — 30 points |
| Scope rationale | Order access and event primitives before booking and moderation integration | Build on approved events and booking; add pricing, payment, entry, cancellation, and waitlist paths |
| Stakeholder-driven additions | Core story set | US-19 and US-20 added following professor feedback |
| Integration evidence | PRs #4, #5, #7, #9, #12, #13, #14, #15 | PRs #38, #40, #50, #51, #52, #58, #59, #62, #63, #65, #67 |

Planning starts the sprint. Agree on the goal before closing the meeting, select ordered Product Backlog items, and break them into tasks of no more than one working day. Keep the goal stable; record negotiated scope changes in the backlog with date, reason, and issue link.

## Definition of Done

A story is done when:

- Its acceptance criteria work, including role/ownership checks and failure behavior.
- Associated acceptance tests include happy and sad paths.
- All RSpec and Cucumber tests pass on the recorded revision.
- Cucumber coverage is at least 90%.
- RSpec coverage is at least 90%.
- Combined coverage is at least 90%.
- RuboCop reports zero offenses in models, controllers, helpers, and tests.
- The change is reviewed, integrated, deployed to production, and verified there.
- Setup and user documentation are updated where applicable.

Record test results and deployment checks in [increments.md](increments.md). GitHub Actions runs lint and security checks. Run RSpec and Cucumber separately. The weekly Scrum record explains major test and deployment issues found in commit history.

## Verification

Use Ruby from `.ruby-version` (currently 4.0.10), install the locked gems, and prepare a local PostgreSQL test database. Run from the repository root:

```bash
bundle install
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec cucumber
bundle exec rubocop app/models app/controllers app/helpers spec features
```

Capture independent suite coverage and combined coverage using the procedure in [increments.md](increments.md). Record the revision, date, test output, and production smoke-check result.
