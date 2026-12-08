# Sprint backlogs

These are reconstructed task breakdowns of the delivered scope, prepared on 7 December 2026. Each implementation, UI, and test cell is a separate task sized for at most one working day; split further if needed. These are planning units, not recorded time spent. Story owners follow the final backlog. PR integration is evidenced in [increments.md](increments.md); original daily task transitions still need tracker evidence.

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

## Daily task updates

Use task IDs such as `US-15-implementation`, `US-15-ui`, `US-15-tests`, `US-15-review`, and `US-15-release` in the actual GitHub Project. Update the board during planning and after each Daily Scrum.

| Date | Task ID | Owner | To do / Doing / Blocked / Done | Next day's concrete action | Blocker and follow-up | Issue/PR/meeting evidence |
|---|---|---|---|---|---|---|
| To be recorded | | | | | | |

Record scope changes separately: date, story, old/new points, reason, and decision link. Do not change the Sprint Goal during the sprint. Improvement actions proposed in [retrospective.md](retrospective.md) need team agreement and tracker tasks before they count as next-sprint backlog work.
