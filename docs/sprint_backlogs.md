# Sprint backlogs

Each story is split into implementation, UI, tests, review, and release tasks. Keep each task to one working day or less and split larger tasks further. Owners match the [product backlog](backlog.md). Track daily progress on the project board.

## Sprint 1

**Why:** Let organizers publish reviewed events and attendees book within capacity.

**What:** US-01, US-02, US-03, US-04, US-05, US-07, US-08, US-10 — **30 points**.

**How:**

| Story | Owner | Implementation task | UI task | Test task |
|---|---|---|---|---|
| US-01 | Darsh | Signup/login/logout and role guards | Form and role navigation | Valid login; invalid credentials and forbidden roles |
| US-02 | Tanvi | Owned event CRUD and draft state | Event form and editor | Valid event; invalid fields and other-owner access |
| US-03 | Ankita | Tier CRUD and capacity validation | Tier table and controls | Valid allocation; overflow and invalid capacity |
| US-04 | Yash | Approved/upcoming public query | Public list and details | Visible approved event; hidden pending/past event |
| US-05 | Varsha | Atomic booking and ticket creation | Booking form and My Tickets | Multi-tier success; insufficient seats and concurrent requests |
| US-07 | Bhagavatiraj | Admin approval/rejection actions | Pending queue and review controls | Approve/reject; unauthorized access |
| US-08 | Bhagavatiraj | Sold-out checks and stale-page handling | Availability and Sold Out message | Full tier; capacity consumed after page load |
| US-10 | Yash | Admin summary queries and access guards | Dashboard and moderation lists | Correct totals; non-admin denied |

## Sprint 2

**Why:** Support the paid-event lifecycle from reviewed pricing to payment, entry, and seat recovery.

**What:** US-06, US-09, US-11, US-12, US-13, US-14, US-15, US-16, US-17, US-18, US-19, US-20 — **30 points**.

**How:**

| Story | Owner | Implementation task | UI task | Test task |
|---|---|---|---|---|
| US-06 | Tanvi | QR credentials and check-in service | Ticket QR display and organizer scanner | Valid scan; wrong event, duplicate and invalid QR |
| US-09 | Ankita | Sales totals from captured prices | Organizer sales/tier dashboard | Confirmed vs reserved; owner isolation |
| US-11 | Varsha | FIFO waitlist and promotion/expiry | Join/leave and reservation notification | Free/paid promotion; duplicates and expiry |
| US-12 | Darsh | Proof upload and submission rules | Proof upload and admin preview | Valid proof; invalid type/size and unauthorized access |
| US-13 | Varsha | Ticket cancellation/refund and seat release | Cancelled ticket state and wallet | Free/paid cancel; refund failure and checked-in ticket |
| US-14 | Bhagavatiraj | Price validation and withdrawal locking | Price fields and read-only reviewed tiers | Valid/free price; invalid price and locked editing |
| US-15 | Bhagavatiraj | Reservations, Checkout and signed webhooks | Checkout summary and payment status | Payment/expiry; invalid signature and repeated webhook |
| US-16 | Tanvi | Theme/navigation and Turbo behavior | Responsive forms, wallet and review queue | Usable workflows with validation and HTML fallback |
| US-17 | Ankita | Expire Stripe session before seat release | Cancel checkout control and feedback | Successful cancellation; Stripe failure and other owner |
| US-18 | Darsh | Similarity ranking and candidate filtering | Similar-event carousel | Relevant future events; insufficient candidates |
| US-19 | Yash | Validated access requests and designated review | Public request and reviewer forms | Approve/reject; duplicate request and reviewer denied |
| US-20 | Yash | Sudo role and workspace guards | Workspace navigation | Cross-workspace access; ordinary roles denied |

## Review and release task for every story

After implementation, UI, and tests, the owner prepares a focused PR, addresses review feedback, and records the merge. The owner then captures the Definition of Done results and verifies the deployed workflow. Each is a separate task of one day or less. A merge alone does not complete the release task.

## Dependency and failure-path notes

The task order below is derived from the actual feature sequence and the state
boundaries found during implementation. A story may be developed in parallel,
but the integrated workflow must respect these dependencies.

| Workstream | Depends on | Failure path to keep explicit | Reason for the order |
|---|---|---|---|
| Authentication and role access | User model and session | Invalid credentials, suspended account, wrong role | Every protected workflow depends on a trusted current user. |
| Event creation and editing | Organizer identity and event model | Missing title, past date, invalid capacity, wrong owner | Validation and ownership should exist before public visibility. |
| Tier capacity | Event capacity and tier associations | Sum exceeds event total; sold count exceeds new capacity | The booking layer needs valid inventory constraints. |
| Admin review | Pending event state | Non-admin action, missing proof, rejected without reason | Public listing must use a reviewed status. |
| Public browsing | Approved future event scope | Pending, rejected, past, or nonexistent event | A public route must not leak unreviewed records. |
| Free booking | Public event and available tier | Stale form, duplicate tier, quantity beyond availability | The transaction is the authority for whether inventory exists. |
| Paid booking | Price snapshot and reservation model | Checkout creation fails, session expires, webhook invalid | Inventory is reserved before payment and issued after verified settlement. |
| Ticket cancellation | Confirmed ticket and payment state | Refund failure, checked-in ticket, event already started | Do not release a paid seat before the refund outcome is known. |
| Waitlist | Reliable seat release | Duplicate entry, expired promotion, no available seat | Promotion must be ordered and transaction-safe. |
| QR check-in | Issued ticket and event ownership | Invalid credential, wrong event, repeat scan | The scan must establish ticket validity and single-use state. |
| Organizer sales | Booking items and states | Pending reservation counted as revenue; other owner data | Reporting must reflect immutable price snapshots and authorization. |
| Admin access request | Public form and designated reviewer | Email already in use, duplicate request, wrong reviewer | Elevated access must have a validated review boundary. |
| Sudo workspace | Sudo role and role navigation | Regular role sees link; cross-owner event access | Workspace breadth must not weaken resource ownership. |

## Sprint 2 planning adjustment

Professor feedback added US-19 and US-20 to the Sprint 2 backlog. The sprint
retained its recorded 30-point total by selecting and estimating these items as
part of the final scope. US-19 contributes 2 points and US-20 contributes 3
points. Their implementation fit the existing role-access work and public
account lifecycle rather than requiring a separate service or new deployment
platform. Refer to [sprint_reviews.md](sprint_reviews.md) and
[weekly_scrum_history.md](weekly_scrum_history.md) for the stakeholder and
engineering context.

## Integration risks recorded during the sprint

- Booking branches needed an explicit review after an early merge was reverted.
- Stripe introduced an external state machine and webhook delivery retries.
- Price editing needed to be blocked after review until withdrawal and resubmission.
- Checkout expiry and user cancellation both had to release inventory safely.
- Waitlist promotion depended on cancellation and expiry semantics being stable.
- QR credentials depended on stable application secrets and ticket ownership.
- Render required production-specific database and broadcast configuration.
- CI security failures required dependency updates, not test expectation changes.
- Schema conflicts appeared when feature branches were integrated with newer develop.
- The final test and deployment evidence must be checked on the actual branch head.

The bug fixes and their rationale are collected in
[weekly_scrum_history.md](weekly_scrum_history.md). The architecture alternatives
and consequences are recorded as [ADRs](adr/README.md).

## Daily task updates

Use task IDs such as `US-15-implementation`, `US-15-ui`, `US-15-tests`, `US-15-review`, and `US-15-release` in the actual GitHub Project. Update the board during planning and after each Daily Scrum.

| Date | Task ID | Owner | To do / Doing / Blocked / Done | Next day's concrete action | Blocker and follow-up | Issue / PR / meeting link |
|---|---|---|---|---|---|---|
| To be recorded | | | | | | |

Record scope changes separately: date, story, old/new points, reason, and decision link. Do not change the Sprint Goal during the sprint. Add agreed improvements from [retrospective.md](retrospective.md) to the next sprint backlog.
