# Sprint planning

## Product Goal

Enable organizers to publish reviewed events and attendees to discover events, book within capacity, pay safely in a sandbox, and manage tickets through cancellation or check-in.

We use Rails, PostgreSQL, server-rendered HTML, RSpec, and Cucumber. The [backlog](backlog.md) and [user stories](user_stories.md) are the scope references. This record replaces the older roadmap whose story numbers and estimates no longer matched the delivered work.

## Record status

The repository contains an initial planning document dated 2 November 2026, after some core features were already merged. It does not establish the original planning meeting date or attendees. The two summaries below reconstruct the final sprint allocations. They must not be presented as contemporaneous meeting minutes.

For charting only, we use provisional reporting windows: Sprint 1, 24 October–2 November 2026; Sprint 2, 3 November–3 December 2026. These follow the initial code and final feature integrations. The team must confirm actual sprint dates from its calendar/tracker before submission. Implementation dates alone do not establish sprint boundaries.

## Sprint 1 — Core event booking

**Goal:** Let an organizer create an event, an admin review it, and an attendee discover and book available tickets without exceeding capacity.

**Selected work:** US-01 (5), US-02 (5), US-03 (5), US-04 (2), US-05 (5), US-07 (3), US-08 (2), US-10 (3). Total: **30 points**.

We build account access first, then events and tier capacity. Approval controls public visibility. Booking creates a booking ID and one ticket ID per seat. Sold-out and concurrent requests must fail safely. The admin dashboard supports review.

**How:** Each owner splits their story into implementation, UI, happy/sad-path tests, and review/release tasks of one day or less. See [Sprint 1 tasks](sprint_backlogs.md#sprint-1). PRs #4, #5, #7, #9, #12, #13, #14, and #15 provide integration evidence.

## Sprint 2 — Payment and event operations

**Goal:** Extend core booking into a usable paid-event lifecycle, including reviewed pricing, checkout, ticket entry, and seat recovery.

**Selected work:** US-06 (3), US-09 (3), US-11 (2), US-12 (2), US-13 (3), US-14 (2), US-15 (3), US-16 (2), US-17 (2), US-18 (3), US-19 (2), US-20 (3). Total: **30 points**.

Venue proof and role access protect publishing. Reviewed prices feed Stripe Sandbox checkout. Reservations protect capacity until payment or expiry. QR check-in supports entry. Cancellation releases seats and the waitlist offers them to the next attendee. Dashboard and recommendations support organizers and discovery.

**How:** Integrate proof/UI/access work, then pricing and payment, then checkout cancellation, sales reporting, QR entry, and cancellation/waitlist behavior. See [Sprint 2 tasks](sprint_backlogs.md#sprint-2). This is the observed dependency sequence, not a claim that the complete scope was selected at the outset.

## Planning meeting record to complete for each sprint

| Field | Sprint 1 | Sprint 2 |
|---|---|---|
| Actual sprint start/end | Team confirmation needed | Team confirmation needed |
| Planning date, time, place/channel | Original record needed | Original record needed |
| Attendees and absences | Original record needed | Original record needed |
| Goal finalized before meeting ended | Confirmation/evidence needed | Confirmation/evidence needed |
| Tracker snapshot of selected stories | Board link needed | Board link needed |
| Capacity, dependencies, and estimate decisions | Original notes needed | Original notes needed |

Planning starts the sprint. Agree on the goal before closing the meeting, select ordered Product Backlog items, and break them into tasks of no more than one working day. Keep the goal stable; record negotiated scope changes in the backlog with date, reason, and issue link.

## Definition of Done

A story is accepted as an Increment only when all of the following have evidence:

- Its acceptance criteria work, including role/ownership checks and failure behavior.
- Associated acceptance tests include happy and sad paths.
- All RSpec and Cucumber tests pass on the recorded revision.
- Cucumber coverage is at least 90%.
- RSpec coverage is at least 90%.
- Combined coverage is at least 90%.
- RuboCop reports zero offenses in models, controllers, helpers, and tests.
- The change is reviewed, integrated, deployed to production, and verified there.
- Setup and user documentation are updated where applicable.

Use [increments.md](increments.md) to record results and release evidence. SimpleCov is configured, but configuration alone does not prove these thresholds. The current GitHub Actions workflow runs lint/security checks; it does not run RSpec or Cucumber.

## Verification

Use Ruby from `.ruby-version` (currently 4.0.10), install the locked gems, and prepare a local PostgreSQL test database. Run from the repository root:

```bash
bundle install
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec cucumber
bundle exec rubocop app/models app/controllers app/helpers spec features
```

Capture independent suite coverage and combined coverage using the procedure in [increments.md](increments.md). Attach the revision, dated output, and production smoke-check result. Passing commands on a later revision do not prove historical sprint acceptance.
