# Weekly Scrum Updates and Meeting Notes

These notes organize the work into weekly discussions using the dated commit,
branch, and pull request history. They are written as readable team updates,
not as verbatim transcripts. The attendance roster is recorded as confirmed by
the project owner: all six team members were present.

## Team and working agreement

- Darsh Tulsiyan — deployment, shared application setup, and project integration.
- Tanvi Patel — event workflows, interface work, and QR check-in.
- Ankita Dan — ticket tiers, organizer reporting, and checkout cancellation.
- Yash Jugade — public browsing, admin access, sudo access, and documentation.
- Varsha Goalla — booking, ticket lifecycle, and waitlist work.
- Bhagavatiraj Yadav — event review, pricing, payment, and sold-out behavior.
- Progress notes below use merged or branch commits as the source of completed work.
- A commit is evidence of a code or documentation change, not proof of a deployment.
- A merged pull request is treated as an integration milestone.
- Fix commits are retained in the weekly notes where they explain a design change.
- Stories US-19 and US-20 were added to Sprint 2 after professor feedback.
- Their issue records are #73 and #74 respectively.
- Meeting discussion is summarized in everyday language from that work history.

## Week 1 — 24–30 October 2026

**Sprint:** Sprint 1, foundational work.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Establish the Rails application and the first end-to-end paths.

### Progress reviewed

- The repository and Rails application were initialized on 24 October.
- Signup, login, logout, and shared role-access helpers were added.
- RSpec and Cucumber support began alongside authentication work.
- PR #4 integrated the initial account and access work on 28 October.
- Event creation and public event browsing were developed on 29 October.
- A Brakeman mass-assignment warning was fixed before event work was integrated.
- PR #5 integrated the event-management work on 30 October.
- The admin dashboard and status-based event pages were added on 30 October.
- Ticket-tier management and event-capacity validation were developed in parallel.

### Engineering discussion

- Role choice must be enforced on server requests, not only hidden in navigation.
- Event ownership must be checked before editing or managing an event.
- Event status is the gate for public visibility and admin review.
- Ticket tiers need their own capacities while respecting the event's total capacity.
- Validation belongs in the model so both browser and request paths use it.
- The mass-assignment warning showed that security scanning is part of normal review.
- Tests should cover both successful account use and denied role access.
- A story is easier to integrate when its UI and request behavior agree on status.

### Decisions and next actions

- Continue with explicit role guards and ownership checks.
- Keep capacity validation in the data model rather than trusting form controls.
- Complete ticket-tier tests and connect them to the organizer workflow.
- Add booking relationships only after the event and tier data shapes are stable.
- Use the PR history to record integration rather than treating branch creation as delivery.

## Week 2 — 31 October–6 November 2026

**Sprint:** Sprint 1, booking and moderation integration.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Join event approval, public visibility, and safe ticket booking.

### Progress reviewed

- Ticket tiers gained unique names within an event and capacity checks.
- Admin review was expanded to include published and rejected event views.
- Booking and ticket associations were added.
- My Tickets was connected to booking and ticket identifiers.
- A concurrency-safe booking flow was implemented.
- Booking request and acceptance tests were added.
- An early booking PR was reverted and then integrated through PR #12.
- Admin approve and reject actions were implemented and tested through PR #13.
- Sold-out display and failure handling were integrated through PR #14.
- Public browsing was integrated through PR #15 on 2 November.
- The Sprint 1 feature set reached 30 points in the burnup record.

### Engineering discussion

- A page-level seat count can become stale between display and form submission.
- The booking transaction must re-check inventory while holding database locks.
- If one tier in a multi-tier request fails, no partial booking should remain.
- Public event queries should exclude pending, rejected, and past events.
- Approval is a server-side state transition, not a cosmetic label.
- Error responses should explain why a booking was refused.
- Request tests and Cucumber scenarios should cover the same customer-visible rule.
- The reverted booking integration reinforced the value of reviewing the merged diff.

### Decisions and next actions

- Keep booking and ticket creation inside a transaction.
- Lock the event and selected tiers while checking and consuming capacity.
- Treat the public visibility rule as a reusable model scope.
- Preserve distinct admin screens for pending, published, and rejected events.
- Carry venue-proof, deployment, and operational work into Sprint 2.

## Week 3 — 7–13 November 2026

**Sprint:** Sprint 2, role access and production foundations.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Support a combined development account and prepare production hosting.

### Progress reviewed

- Sudo role access rules were added on 3 November.
- Sudo workspace navigation was expanded on 7 November.
- Render build and production database configuration were added on 10 November.
- Action Cable configuration was revised for production hosting.
- Unused Solid adapters were removed from the deployment setup.
- Development-only admin provisioning was moved to environment-based setup.
- Admin provisioning diagnostics were added to make setup failures easier to inspect.
- Local sudo seeding was added on 11 November.
- Rails security patch updates were incorporated during environment setup.

### Engineering discussion

- Sudo access supports local testing but must not erase event ownership rules.
- One login should expose workspaces while controllers retain resource-level checks.
- Seed credentials belong in environment variables, not source-controlled defaults.
- Development seeds must not silently change an existing user's role.
- Render needs explicit production database and cable configuration.
- A development adapter that works in one process may not support deployed workers.
- Configuration should follow the deployment environment rather than local assumptions.
- Diagnostics reduce guesswork when an environment-based admin cannot be provisioned.

### Decisions and next actions

- Keep the sudo seed local and configurable through `SUDO_EMAIL` and `SUDO_PASSWORD`.
- Maintain separate production provisioning controls and development seed behavior.
- Continue testing access boundaries for admin, attendee, and organizer views.
- Add event proof submission before claiming a complete publish workflow.
- Verify hosted configuration after the feature branches are integrated.

## Week 4 — 14–20 November 2026

**Sprint:** Sprint 2, event proof and admin-access request flow.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Strengthen event publication evidence and improve the UI.

### Progress reviewed

- Authorization-document proof logic and tests were updated on 14 November.
- PR #38 integrated the venue-document workflow on 15 November.
- The document flow supports approved formats and restricted access.
- The event-management interface was redesigned and integrated through PR #40.
- Upload errors gained logging to aid diagnosis.
- The public admin-access request form was added on 19 November.
- The access-request model and secure request path were started on 15 November.

### Engineering discussion

- Proof must remain private even when the event becomes public.
- The owner and authorized admins are the only roles that should retrieve proof.
- Validation should reject unsupported formats and oversized uploads before review.
- Upload handling needs clear user errors and useful server-side diagnostics.
- A public request for admin privileges must not immediately grant those privileges.
- The requested email must not already be assigned to a different account role.
- The UI should expose progress and errors without weakening server validation.
- Accessibility and responsive behavior should be considered across role workspaces.

### Decisions and next actions

- Keep admin access requests separate from normal role selection during signup.
- Add a designated reviewer and explicit approval/rejection outcomes.
- Keep document access checks in the controller and storage-serving path.
- Continue improving the event form while retaining an HTML fallback.
- Add tests for duplicate requests, invalid documents, and unauthorized retrieval.

## Week 5 — 21–27 November 2026

**Sprint:** Sprint 2, recommendations, prices, and admin-request review.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Finish request review, prepare paid booking, and clarify the backlog.

### Progress reviewed

- Ruby was updated to 4.0.10 and its lockfile was committed on 22 November.
- Designated-admin review for access requests was implemented on 23 November.
- Combined RSpec and Cucumber coverage reporting was enabled.
- Similar-event TF-IDF and cosine-similarity ranking was added on 23 November.
- Recommendation decision-path tests followed the ranking implementation.
- Local sudo credentials and guard tests were added on 27 November.
- Ticket-tier prices and public price display were added on 26 November.
- Model and request tests were added for ticket-tier pricing.
- Reviewed events gained a withdrawal path before editing ticket prices.
- Admin-access request validation and authorization paths received more coverage.

### Engineering discussion

- Prices must be stored in integer cents to avoid floating-point money errors.
- A booking needs a price snapshot so later tier edits cannot change past totals.
- Reviewed event prices should not change without withdrawing and resubmitting.
- An event with bookings cannot be withdrawn for a pricing edit.
- Recommendation ranking should filter to public future events before scoring.
- Coverage reports need independent RSpec and Cucumber inputs before combining.
- Sudo access should simplify testing but preserve organizer ownership boundaries.
- The admin request reviewer should be explicit and protected from ordinary admins.

### Stakeholder feedback and next actions

- Professor feedback added admin-access request and sudo-workspace stories to Sprint 2.
- US-19 records the request, review, approval, and rejection lifecycle.
- US-20 records the development sudo account and multi-workspace access rules.
- These stories were added to the sprint backlog rather than left as future ideas.
- The team continued with paid checkout after pricing and reservation rules were clear.

## Week 6 — 28 November–4 December 2026

**Sprint:** Sprint 2, payment and event operations.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Complete paid checkout, event entry, cancellation, and waitlist paths.

### Progress reviewed

- Ruby security advisories caused the GitHub `scan_ruby` job to fail.
- Rails, Puma, Net::SSH, msgpack, and related lockfile entries were updated.
- Bundler Audit then reported no known vulnerabilities on the updated branch.
- PR #58 integrated ticket-tier pricing and review restrictions.
- PR #59 integrated Stripe Sandbox payment and webhook handling.
- A booking reservation stores tier quantities, price snapshots, and a total.
- Free bookings confirm immediately; paid bookings reserve seats until completion.
- Signed webhooks confirm payment and issue tickets idempotently.
- PRs #51 and #52 were integrated after resolving schema conflicts with `develop`.
- QR check-in work was integrated through PR #62.
- Checkout cancellation expires the Stripe session before releasing inventory.
- Organizer sales reporting distinguishes confirmed revenue from pending reservations.
- Ticket cancellation and FIFO waitlist work were integrated through PR #67.
- PostgreSQL-backed Action Cable broadcasting was selected for deployed updates.
- Fixes addressed expired reservations, cancelled-wallet counts, and live seat updates.

### Engineering discussion

- Seat reservations must count against availability before tickets are issued.
- Payment success is accepted only from a verified webhook, not a return URL.
- Duplicate webhook delivery must not issue duplicate tickets.
- A failed Stripe session expiration must leave the reservation intact.
- Cancelled tickets remain stored so ticket history and audit behavior are stable.
- A waitlist is ordered by creation time and promotes one eligible attendee at a time.
- Paid waitlist promotions create a time-limited reservation.
- Live updates must safely handle missing booking items and status transitions.
- Production broadcasts need a shared backend across web workers.
- GitHub security failures were dependency findings, not application test failures.

### Decisions and next actions

- Keep money as integer cents and retain the captured price on booking items.
- Use pessimistic locks around capacity checks and seat changes.
- Keep webhook processing idempotent and verify event signatures.
- Confirm QR ticket ownership and event scope before allowing check-in.
- Verify the merged test suite and production settings after integration.

## Week 7 — 5–7 December 2026

**Sprint:** Sprint 2 closeout and documentation.

**Attendance:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj — present.

**Weekly focus:** Reconcile stories, review sprint outcomes, and complete project records.

### Progress reviewed

- User-story acceptance criteria were revised for clarity and project alignment.
- Issue links for US-19 and US-20 were added to the story record.
- Organizer dashboard scope was clarified around sales and tier breakdowns.
- Sprint review points and completion records were added.
- The Stripe branch documentation was updated in several commits.
- A checklist completion pass was committed on 7 December.
- PR #75 contains sprint-review and documentation updates for review.
- The final backlog records 20 stories and 60 points across two sprints.

### Engineering discussion

- Story IDs and issue URLs need to agree across backlog and user-story files.
- Story implementation completion is distinct from production release acceptance.
- Test coverage reports should identify the revision and the suite being measured.
- A README or checklist should not imply a deployment without a deployed revision.
- Documented technical rationale should point to code, tests, or an ADR.
- Security and deployment checks should be recorded as dated evidence.
- Scrum notes should capture work and decisions without inventing direct quotations.

### Closeout actions

- Keep the product backlog at 60 points and note the professor-driven Sprint 2 additions.
- Preserve PR and commit links for every major integration.
- Keep production verification separate from local test results.
- Review remaining test-mapping gaps before making a blanket coverage claim.
- Keep the deployment and release checklist synchronized with recorded evidence.

## Cross-week engineering decisions

### Authorization and role separation

- Normal users receive only the workspace allowed by their role.
- The sudo role exposes all workspaces for development support.
- Sudo workspace access does not bypass organizer event ownership.
- Admin access requests create a reviewable workflow instead of public role selection.
- A designated reviewer controls access-request approval and rejection.
- Controller guards remain the authority even when navigation links are visible.

### Booking, inventory, and payment

- Ticket tiers define capacity within an event-wide upper bound.
- A booking request validates every selected tier before any ticket is issued.
- Pessimistic database locks protect concurrent seat claims.
- Pending paid checkouts reserve seats; confirmed tickets represent completed payment.
- Free bookings can be confirmed immediately under the same capacity rules.
- Captured unit prices make booking totals stable after an organizer changes a tier.
- Signed webhooks, rather than browser redirects, confirm external payment.
- Idempotency prevents repeated webhook events from duplicating ticket issuance.
- Expired or cancelled checkout releases reserved inventory only after safe state change.

### Ticket lifecycle and event operations

- QR credentials are unique and checked against ticket and event ownership.
- Duplicate check-in is rejected to prevent ticket reuse.
- Ticket cancellation preserves records while changing the ticket's active status.
- Paid cancellation attempts a refund before the seat is released.
- Waitlist promotion follows FIFO order and has separate free and paid paths.
- Live seat updates broadcast the effective availability, including active reservations.
- Organizer sales summaries distinguish paid/confirmed results from pending holds.

### UI, tests, and deployment

- Server-rendered HTML is the baseline and progressive Turbo updates enhance it.
- Forms retain validation feedback and a usable non-JavaScript fallback.
- RSpec covers model, service, request, and helper rules.
- Cucumber covers customer-visible workflows and failure paths.
- RuboCop, Brakeman, Bundler Audit, and importmap audit provide distinct checks.
- Render configuration uses environment variables for credentials and production settings.
- PostgreSQL-backed broadcasting shares state across production workers.
- Local success does not by itself prove hosted deployment success.

## Bug and issue register derived from history

| Area | Observed issue | Change visible in history | Engineering reason |
|---|---|---|---|
| Event security | Brakeman mass-assignment warning | Strong parameters and scan correction | Prevent untrusted fields from changing protected state |
| Booking | Concurrent requests could oversell | Pessimistic locking and transactions | Serialize capacity decisions at the database |
| CI | RuboCop and Rack-related violations | Formatting and dependency updates | Keep CI checks deterministic and passing |
| Event proof | Upload failures were difficult to diagnose | Error logging and request tests | Preserve safe user messaging while improving diagnosis |
| Deployment | Render adapter/database mismatch | Production configuration and PostgreSQL changes | Match hosted runtime behavior to supported services |
| Pricing | Reviewed tiers could be edited without review | Withdrawal and resubmission rules | Preserve admin-reviewed price integrity |
| Checkout | A browser return could be mistaken for payment | Signed webhook confirmation | Trust verified server-to-server payment events |
| Checkout | Repeated events could create duplicate tickets | Idempotent webhook handling | Make retries safe under at-least-once delivery |
| Inventory | Pending payment reservations were miscounted | Computed reserved quantity and expiry filtering | Keep availability aligned with active holds |
| Cancellation | Failed Stripe expiry could release seats early | Expire session before local cancellation | Avoid two systems disagreeing about inventory |
| Wallet | Cancelled unpaid bookings were miscategorized | Status filters and count fixes | Keep payment and ticket lifecycle states distinct |
| Waitlist | Expiry and status changes missed live updates | Re-promotion and broadcast guards | Keep the queue and public seat count synchronized |
| QR check-in | Repeat scans could reuse a ticket | State checks and concurrency coverage | Preserve one-entry-per-ticket behavior |
| Documentation | Story records and issue IDs drifted | Story/link revisions | Make backlog scope traceable to GitHub issues |
| Sudo configuration | US-20 says `SUDO_EMAIL` and `SUDO_PASSWORD`; current development seed uses fixed values | Seed and story need reconciliation | Do not claim environment-based sudo credentials until implemented |

## How to update these notes

- Add a dated weekly section when a new sequence of commits changes sprint scope.
- Link to the specific PR or commit rather than paraphrasing unverified conversations.
- Keep attendance based on an explicit team confirmation.
- Record professor feedback as stakeholder input without inventing quotations.
- Distinguish implementation completion from a verified deployment.
- Update the backlog, burnup data, increment record, and user stories together.
- Record a bug's symptom, reproduction, fix commit, and regression test when available.
- Record a design choice with its consequences and point to the corresponding ADR.
- Keep sprint points in agreement across planning, backlog, and sprint review records.
- Treat each closeout as evidence-backed, not as an assumption based on merged code.
- Compare the acceptance criteria with the implementation before marking a story done.
- Keep failure-path behavior visible in request and acceptance tests.
- Review schema changes alongside the migrations that produce them.
- Check the full branch diff when integrating stacked feature work.
- Record the reason for dependency updates when they address an advisory.
- Keep secret names documented while keeping secret values out of source control.
- Confirm that event status changes preserve the public visibility rules.
- Confirm that refunds and payment failures leave inventory in a safe state.
- Review organizer and attendee screens using records owned by another user.
- Capture a production URL and deployed revision when a release is verified.
