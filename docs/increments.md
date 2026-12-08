# Increments and release checks

This file summarizes delivered features, their tests, and the release checks for each sprint. A completed Increment meets the [Definition of Done](planning.md#definition-of-done).

## Sprint 1

**Value:** Organizers can create events and allocate ticket capacity. Admins can control public visibility. Attendees can find events, book available seats, and see booking/ticket identifiers.

**Integrated scope:** US-01, US-02, US-03, US-04, US-05, US-07, US-08, US-10 — 30 points. Feature PRs: PRs #4, #5, #7, #9, #12, #13, #14, #15. See the linked [milestones](burndown.md#source-milestones).

**Acceptance demonstration:** Account login → organizer event/tier creation → admin approval → public event → booking → My Tickets. Include invalid login, unauthorized moderation, and sold-out requests. Run against the actual reviewed revision; later proof-submission rules should not be attributed to this early release.

## Sprint 2

**Value:** Organizers can publish reviewed prices, accept sandbox payment, inspect sales, and check attendees in. Attendees can cancel and recover seats through the waitlist. Proof review, access requests, role workspaces, and recommendations extend the product.

**Integrated scope:** US-06, US-09, US-11, US-12, US-13, US-14, US-15, US-16, US-17, US-18, US-19, US-20 — 30 points. Feature PRs: PRs #38, #40, #50, #51, #52, #58, #59, #62, #63, #65, #67. Follow-up production broadcast change: `8f75248`.

**Acceptance demonstration:** Submit venue proof → approve event → reserve paid seats → Stripe Sandbox checkout → signed webhook confirmation → ticket QR → organizer sales → ticket cancellation/refund → waitlist promotion → check-in. Also demonstrate payment failures, webhook repeats, invalid QR, and forbidden actions.

## Test traceability

Paths are relative to the repository root. Include happy and sad paths in automated tests and verify interactive UI behavior in the browser.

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
| US-16 | Shared UI exercised by features; theme/mobile interaction checks pending | spec/requests/events_spec.rb; spec/requests/admin_spec.rb; spec/requests/tickets_spec.rb |
| US-18 | No dedicated recommendation acceptance feature identified; verify/add relevant scenarios before claiming Done | spec/services/event_recommender_spec.rb |
| US-19 | features/admin_access_requests.feature | spec/models/admin_access_request_spec.rb; spec/requests/admin_access_requests_spec.rb |
| US-20 | features/sudo_role_views.feature | spec/models/user_role_access_spec.rb; spec/requests/sudo_role_views_spec.rb |

## Release checklist

| Gate | Required result | Status |
|---|---|---|
| Happy/sad acceptance paths | Associated scenarios for each item | Sources mapped above; item-level gaps require verification |
| All tests | Full RSpec and Cucumber suites pass | Fresh dated output needed |
| RSpec coverage | At least 90% | Separate report needed |
| Cucumber coverage | At least 90% | Separate report needed |
| Combined coverage | At least 90% | Combined report needed |
| RuboCop | Zero offenses in models/controllers/helpers/tests | Dated output needed |
| Production | Deployed revision and successful smoke check | Deployment record pending |
| Sprint Review | Demo with TA or instructor attending | Review notes pending |

Record line and branch coverage separately. Keep both individual suite reports and the combined report.

### Independent and combined coverage

Run from the repository root after preparing PostgreSQL. Use a fresh timestamp in the report paths for each run so older cached results are kept separate. The commands below use `20261207`; change that suffix for later runs. `.simplecov` tracks application Ruby files and enables branch coverage.

```bash
bundle exec ruby -rsimplecov -e 'SimpleCov.coverage_dir("tmp/assessment-20261207-rspec"); load Gem.bin_path("rspec-core", "rspec")'
bundle exec ruby -rsimplecov -e 'SimpleCov.coverage_dir("tmp/assessment-20261207-cucumber"); load Gem.bin_path("cucumber", "cucumber")'
bundle exec ruby -rsimplecov -e 'SimpleCov.collate(["tmp/assessment-20261207-rspec/.resultset.json", "tmp/assessment-20261207-cucumber/.resultset.json"], "rails") { coverage_dir "tmp/assessment-20261207-combined"; track_files "app/**/*.rb"; enable_coverage :branch }'
bundle exec rubocop app/models app/controllers app/helpers spec features
```

Keep each suite's HTML report and command output as well as the combined report. Do not reuse a report directory with cached results for a different run.

## Release record

Complete one row for each accepted increment/release. Multiple story releases within a sprint are valid; demonstrate their sum in the Sprint Review.

| Sprint / stories | Commit / PR | Test and coverage outputs | Lint result | Production deploy ID / timestamp | Smoke-check result | Review notes |
|---|---|---|---|---|---|---|
| 1 — release checks pending | | | | | | |
| 2 — release checks pending | | | | | | |

Production URL: [BookMyEvent](https://bookmyevent-v7g5.onrender.com/). Record the deployed revision and smoke-check result with each release.

## Delivery and velocity

Each sprint contains 30 implemented points, with stories assigned to all six developers. The [burnup records](burndown.md) show integration dates. Calculate accepted velocity from stories that passed all release checks by the sprint end. Accepted totals are pending.
