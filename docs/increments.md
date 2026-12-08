# Increments and release evidence

An Increment is usable work that meets the Definition of Done, not simply merged code. This file connects the implemented scope to review demonstrations and the evidence still needed for acceptance. No fresh test, coverage, lint, or production results are asserted by this documentation update.

## Sprint 1

**Value:** Organizers can create events and allocate ticket capacity. Admins can control public visibility. Attendees can find events, book available seats, and see booking/ticket identifiers.

**Integrated scope:** US-01, US-02, US-03, US-04, US-05, US-07, US-08, US-10 — 30 points. Integration evidence: PRs #4, #5, #7, #9, #12, #13, #14, #15. See the linked [milestones](burndown.md#source-milestones).

**Acceptance demonstration:** Account login → organizer event/tier creation → admin approval → public event → booking → My Tickets. Include invalid login, unauthorized moderation, and sold-out requests. Run against the actual reviewed revision; later proof-submission rules should not be attributed to this early release.

## Sprint 2

**Value:** Organizers can publish reviewed prices, accept sandbox payment, inspect sales, and check attendees in. Attendees can cancel and recover seats through the waitlist. Proof review, access requests, role workspaces, and recommendations extend the product.

**Integrated scope:** US-06, US-09, US-11, US-12, US-13, US-14, US-15, US-16, US-17, US-18, US-19, US-20 — 30 points. Integration evidence: PRs #38, #40, #50, #51, #52, #58, #59, #62, #63, #65, #67. Follow-up production broadcast change: `8f75248`.

**Acceptance demonstration:** Submit venue proof → approve event → reserve paid seats → Stripe Sandbox checkout → signed webhook confirmation → ticket QR → organizer sales → ticket cancellation/refund → waitlist promotion → check-in. Also demonstrate payment failures, webhook repeats, invalid QR, and forbidden actions.

## Test traceability

Paths below are relative to the repository root. Inspect the scenarios/examples for individual happy and sad paths; filenames alone do not prove acceptance criteria are satisfied. UI behavior also needs a browser demonstration.

| Stories | Acceptance tests | RSpec examples |
|---|---|---|
| US-01 | features/authentication.feature | spec/models/user_spec.rb; spec/requests/authentication_spec.rb |
| US-02, US-04 | features/events.feature | spec/models/event_spec.rb; spec/requests/events_spec.rb |
| US-03, US-14 | features/ticket_tiers.feature; features/price_review.feature | spec/models/ticket_tier_spec.rb; spec/requests/ticket_tiers_spec.rb; spec/requests/ticket_tier_pricing_spec.rb; spec/requests/event_price_review_spec.rb |
| US-05, US-08 | features/bookings.feature; features/sold_out.feature | spec/models/booking_spec.rb; spec/models/booking_concurrency_spec.rb; spec/requests/sold_out_spec.rb |
| US-07, US-10 | features/event_approval.feature; features/admin.feature | spec/requests/event_approval_spec.rb; spec/requests/admin_spec.rb |
| US-06 | No dedicated QR acceptance feature identified; supply automated happy/sad-path acceptance coverage before claiming Done | spec/services/ticket_check_in_service_spec.rb; spec/models/ticket_check_in_concurrency_spec.rb; spec/requests/check_ins_spec.rb |
| US-09 | features/bookings.feature (confirmed sales, reserved seats, and another organizer's sales) | spec/requests/organizer_spec.rb |
| US-11 | features/waitlist.feature | spec/models/waitlist_entry_spec.rb; spec/services/waitlist_notifier_spec.rb; spec/requests/waitlist_entries_spec.rb |
| US-12 | features/event_documents.feature | spec/requests/event_documents_spec.rb |
| US-13 | features/ticket_cancellation.feature | spec/services/ticket_canceller_spec.rb; spec/requests/ticket_cancellation_spec.rb |
| US-15, US-17 | features/bookings.feature covers checkout cancellation happy/sad paths; no dedicated paid Checkout-to-webhook acceptance scenario identified for US-15 | spec/models/booking_reservation_spec.rb; spec/services/stripe_checkout_spec.rb; spec/requests/stripe_checkout_flow_spec.rb; spec/requests/stripe_webhooks_spec.rb; spec/services/stripe_checkout_cancellation_spec.rb |
| US-16 | Shared UI exercised by features; dedicated theme/mobile interaction checks need evidence | spec/requests/events_spec.rb; spec/requests/admin_spec.rb; spec/requests/tickets_spec.rb |
| US-18 | No dedicated recommendation acceptance feature identified; verify/add relevant scenarios before claiming Done | spec/services/event_recommender_spec.rb |
| US-19 | features/admin_access_requests.feature | spec/models/admin_access_request_spec.rb; spec/requests/admin_access_requests_spec.rb |
| US-20 | features/sudo_role_views.feature | spec/models/user_role_access_spec.rb; spec/requests/sudo_role_views_spec.rb |

## Quality evidence to capture per accepted revision

| Gate | Required result | Evidence status |
|---|---|---|
| Happy/sad acceptance paths | Associated scenarios for each item | Sources mapped above; item-level gaps require verification |
| All tests | Full RSpec and Cucumber suites pass | Fresh dated output needed |
| RSpec coverage | At least 90% | Separate report needed |
| Cucumber coverage | At least 90% | Separate report needed |
| Combined coverage | At least 90% | Combined report needed |
| RuboCop | Zero offenses in models/controllers/helpers/tests | Dated output needed |
| Production | Deployed revision and successful smoke check | Release/deploy evidence needed |
| Sprint Review | Demo with TA or instructor attending | Original review evidence needed |

Record coverage line and branch percentages separately, retaining the underlying reports. Confirm which coverage measure the instructor assesses; do not silently substitute combined coverage for either suite's result.

### Independent and combined coverage

Run from the repository root after preparing PostgreSQL. Use a fresh timestamp in the report paths for each run so older cached results cannot contaminate the evidence. The commands below use `20261207`; change that suffix for later runs. `.simplecov` tracks application Ruby files and enables branch coverage.

```bash
bundle exec ruby -rsimplecov -e 'SimpleCov.coverage_dir("tmp/assessment-20261207-rspec"); load Gem.bin_path("rspec-core", "rspec")'
bundle exec ruby -rsimplecov -e 'SimpleCov.coverage_dir("tmp/assessment-20261207-cucumber"); load Gem.bin_path("cucumber", "cucumber")'
bundle exec ruby -rsimplecov -e 'SimpleCov.collate(["tmp/assessment-20261207-rspec/.resultset.json", "tmp/assessment-20261207-cucumber/.resultset.json"], "rails") { coverage_dir "tmp/assessment-20261207-combined"; track_files "app/**/*.rb"; enable_coverage :branch }'
bundle exec rubocop app/models app/controllers app/helpers spec features
```

Keep each suite's HTML report and command output as well as the combined report. Do not reuse a report directory with cached results for a different run. These instructions do not add CI or enforce thresholds in application configuration; that would require changes outside this documentation task.

## Release record

Complete one row for each accepted increment/release. Multiple story releases within a sprint are valid; demonstrate their sum in the Sprint Review.

| Sprint / stories | Commit / PR | Test and coverage outputs | Lint result | Production deploy ID / timestamp | Smoke-check result | Review evidence |
|---|---|---|---|---|---|---|
| 1 — pending original acceptance evidence | | | | | | |
| 2 — pending original acceptance evidence | | | | | | |

Production URL: [BookMyEvent](https://bookmyevent-v7g5.onrender.com/). A URL by itself does not prove which revision is running or that a workflow passed.

## Delivery and velocity

The final backlog assigns 30 implemented points to each sprint and at least one story to every developer in each sprint. Integration dates are in the burnup source table. Accepted velocity must count only stories meeting the Definition of Done by the actual sprint end; it cannot yet be verified from these documents. Do not report the 30-point integration totals as verified accepted velocity until the quality/release records and sprint dates are confirmed.
