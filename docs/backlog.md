# BookMyEvent Product Backlog

This backlog is built from [user_stories.md](user_stories.md) and the team's [GitHub issues](https://github.com/DarshTulsiyan/bookmyevent/issues).

## Product Goal

Enable organizers to publish reviewed events and attendees to discover events, book within capacity, pay safely in a sandbox, and manage tickets through cancellation or check-in.

## How we maintain this backlog

The tables below show the final scope for each sprint. The story IDs, owners, and estimates match [user_stories.md](user_stories.md). Lower-level tasks are in [sprint_backlogs.md](sprint_backlogs.md).

GitHub issues linked from each user story provide item-level tracking. **GitHub Project board:** Link pending. At planning, select stories and record any scope/estimate changes. At review, record stakeholder feedback and reorder or add work. During Daily Scrum, update task status and the next day's plan. Keep the [daily chart data](burndown.md) consistent with the tracker.

**Status key:** ✅ Implemented · 🟡 In Progress · ⬜ To Do. “Done” below refers to implementation. Release checks are tracked in [increments.md](increments.md).

**Scope:** Sprint 1 = 30 points; Sprint 2 = 30 points; total = 60 points. US-19 is admin access requests (2 points), and US-20 is sudo workspace access (3 points).

## Stakeholder feedback and scope evolution

Professor feedback during the project added US-19 and US-20 to Sprint 2. The
change turns two support needs into explicit, testable backlog items: a controlled
path for granting admin access and a local sudo account for role-workspace testing.
Both stories were estimated at planning time and included in the 30-point Sprint 2
scope. Their issue links are #73 and #74. The story descriptions and criteria live
in [user_stories.md](user_stories.md); the week-by-week decision record is
[weekly_scrum_history.md](weekly_scrum_history.md).

The implementation history shows several other dependencies that shaped order:

- Event and tier capacity rules were implemented before booking so all later
  booking paths could use one source of inventory validation.
- Public discovery depends on event approval and future start time.
- Pricing depends on ticket tiers; checkout depends on price snapshots.
- Payment confirmation depends on signed webhook processing rather than a browser
  redirect.
- Cancellation and waitlist promotion depend on reliable release of reserved or
  sold seats.
- QR check-in depends on issued ticket credentials and event ownership checks.
- Organizer sales summaries depend on booking item snapshots and booking states.
- Live seat counts depend on the same availability calculation used by booking.

## Engineering issues reflected in backlog decisions

| Issue observed during implementation | Backlog or design consequence | Evidence area |
|---|---|---|
| A stale event page could submit after inventory changed | Recheck and lock selected tiers during booking | US-05; booking concurrency specs |
| Public event status could be confused with a display label | Keep approval status as a server-side visibility rule | US-04, US-07, US-10 |
| Organizers could attempt to exceed event capacity across tiers | Enforce combined capacity in model validations | US-03, US-14 |
| A paid booking needed an inventory hold before payment settled | Add pending booking state and expiration | US-15, US-17 |
| Tier prices could change after a sale | Snapshot tier name and unit price on booking items | US-09, US-14, US-15 |
| Repeated or forged webhook events could affect tickets | Verify signature and make processing idempotent | US-15; Stripe webhook specs |
| Refund failure could release a seat before payment reversal | Complete refund handling before local cancellation | US-13 |
| Waitlist promotion could double-claim an opened seat | Lock inventory and promote FIFO entries | US-11 |
| QR scan could be replayed or applied to another event | Verify credential, ownership, event, and check-in state | US-06 |
| Production broadcasts differ from a single-process local adapter | Use a shared PostgreSQL adapter for production | US-11; deployment configuration |

These entries explain why later work is sequenced after its data and state
dependencies. They do not change the estimates or acceptance criteria in the
current story table.

---

## Team

| Member | GitHub |
|---|---|
| Darsh Tulsiyan | [@DarshTulsiyan](https://github.com/DarshTulsiyan) |
| Tanvi Patel | [@Tanu1007](https://github.com/Tanu1007) |
| Ankita Dan | [@ankitadan](https://github.com/ankitadan) |
| Yash Jugade | [@yashjugade-tamu](https://github.com/yashjugade-tamu) |
| Varsha Goalla | [@varshagoalla](https://github.com/varshagoalla) |
| Bhagavatiraj Yadav | [@Bhagavatiraj](https://github.com/Bhagavatiraj) |

---

## Sprint 1 — 30 points total (5 per member)

| ID | Story | Owner | Points | Status |
|---|---|---|---|---|
| US-01 | User Sign Up, Log In, and Log Out | Darsh Tulsiyan | 5 | ✅ Done |
| US-02 | Organizer Creates an Event | Tanvi Patel | 5 | ✅ Done |
| US-03 | Organizer Defines Ticket Tiers with Capacity | Ankita Dan | 5 | ✅ Done |
| US-04 | Attendee Browses Public Events | Yash Jugade | 2 | ✅ Done |
| US-10 | Role-Aware Admin Dashboard and Event Review | Yash Jugade | 3 | ✅ Done |
| US-05 | Attendee Books Tickets and Receives a Booking ID with Ticket IDs | Varsha Goalla | 5 | ✅ Done |
| US-07 | Admin Approves or Rejects Events | Bhagavatiraj Yadav | 3 | ✅ Done |
| US-08 | Sold-Out Message When Capacity Is Full | Bhagavatiraj Yadav | 2 | ✅ Done |

### Sprint 1 — Acceptance checklists

#### US-01: User Sign Up, Log In, and Log Out ✅
*5 pts — Darsh Tulsiyan*
- [x] Sign up with valid details and role selection (Attendee or Organizer); admin access requires review.
- [x] Log in with valid credentials and access role-appropriate features.
- [x] Log out securely to end the session.

#### US-02: Organizer Creates an Event ✅
*5 pts — Tanvi Patel*
- [x] Organizer enters title, description, venue, date, and total capacity.
- [x] System assigns a unique Event ID and creates a draft; venue-proof submission moves it to pending approval.

#### US-03: Organizer Defines Ticket Tiers with Capacity ✅
*5 pts — Ankita Dan*
- [x] Organizer sets tier names and individual capacities.
- [x] System assigns a unique ID to each tier.
- [x] Total tier capacities cannot exceed the event's total capacity.

#### US-04: Attendee Browses Public Events ✅
*2 pts — Yash Jugade*
- [x] Approved public events listed with title, date, venue, and available spots.
- [x] User can click an event to view full details.
- [x] Pending and rejected events are hidden from the public.

#### US-10: Role-Aware Admin Dashboard and Event Review ✅
*3 pts — Yash Jugade*
- [x] Dashboard shows user and event totals and counts by event status and user role.
- [x] Separate pages for pending, published, and rejected events.
- [x] Admin can approve or reject pending events; rejection requires a reason.
- [x] Users table lists all accounts with role and status.
- [x] All admin pages restricted to authorized admin users.
- [x] RSpec and Cucumber coverage for admin access and workflows.

#### US-05: Attendee Books Tickets and Receives a Booking ID with Ticket IDs ✅
*5 pts — Varsha Goalla*
- [x] Attendee selects quantities across tiers and books an approved event.
- [x] System creates one booking with a unique Booking ID.
- [x] One ticket per seat, each with a unique Ticket ID, linked to the booking.
- [x] Available capacity decremented for each selected tier.
- [x] If any tier lacks seats, nothing is booked and an error is shown.

#### US-07: Admin Approves or Rejects Events ✅
*3 pts — Bhagavatiraj Yadav*
- [x] Admin reviews pending events and sets status to approved or rejected.
- [x] Approved events become visible on the public listing.
- [x] Rejected events remain hidden.

#### US-08: Sold-Out Message When Capacity Is Full ✅
*2 pts — Bhagavatiraj Yadav*
- [x] System blocks registration when capacity reaches 0.
- [x] System displays a clear "Sold Out" message.
- [x] No ticket or booking record is created for sold-out tiers.

---

## Sprint 2 — 30 points total (5 per member)

| ID | Story | Owner | Points | Status |
|---|---|---|---|---|
| US-06 | QR Code-Based Event Check-In | Tanvi Patel | 3 | ✅ Done |
| US-16 | UI Design System and Responsive Layout | Tanvi Patel | 2 | ✅ Done |
| US-14 | Organizer Configures Ticket Tier Prices | Bhagavatiraj Yadav | 2 | ✅ Done |
| US-15 | Stripe Sandbox Payment for Ticket Bookings | Bhagavatiraj Yadav | 3 | ✅ Done |
| US-09 | Organizer Dashboard | Ankita Dan | 3 | ✅ Done |
| US-17 | Attendee Cancels a Pending Checkout | Ankita Dan | 2 | ✅ Done |
| US-19 | Admin Access Request and Promotion | Yash Jugade | 2 | ✅ Done |
| US-20 | Sudo Role with Access to All Workspaces | Yash Jugade | 3 | ✅ Done |
| US-11 | Waitlist for Sold-Out Tiers | Varsha Goalla | 2 | ✅ Done |
| US-13 | Attendee Cancels a Confirmed Ticket | Varsha Goalla | 3 | ✅ Done |
| US-12 | Organizer Uploads Venue Booking Proof for Admin Review | Darsh Tulsiyan | 2 | ✅ Done |
| US-18 | Recommender System — Similar Events | Darsh Tulsiyan | 3 | ✅ Done |

### Sprint 2 — Acceptance checklists

#### US-06: QR Code-Based Event Check-In ✅
*3 pts — Tanvi Patel*
- [x] Each ticket has a unique, securely generated QR token.
- [x] Attendees can view their QR codes from My Tickets.
- [x] Organizers can scan QR codes on the event day to check in attendees.
- [x] Successful scan marks the ticket as checked in with a timestamp.
- [x] Duplicate check-ins are rejected with an appropriate message.
- [x] Invalid QR codes are rejected.
- [x] Only the event's organizer can perform check-ins for their events.

#### US-16: UI Design System and Responsive Layout ✅
*2 pts — Tanvi Patel*
- [x] Light/dark theme toggle with persistence, responsive layout, mobile navigation drawer, toast notifications, styled confirm dialog.
- [x] Events: live search, sort, grid/list toggle, tier availability meter, countdown.
- [x] Booking: ticket quantity stepper with live order summary.
- [x] Organizer form: live preview, ticket tier CRUD without page reload (Turbo Streams).
- [x] Admin: stat cards, filterable users table, compact moderation queue.

#### US-14: Organizer Configures Ticket Tier Prices ✅
*2 pts — Bhagavatiraj Yadav*
- [x] Only the owning organizer can set or change tier prices.
- [x] Accepts zero (free) or positive amounts with up to two decimal places.
- [x] Invalid prices show inline validation errors.
- [x] Event details page displays each tier's price and currency.
- [x] Reviewed tiers are locked; eligible events must be withdrawn to draft and resubmitted for approval after editing.

#### US-15: Stripe Sandbox Payment for Ticket Bookings ✅
*3 pts — Bhagavatiraj Yadav*
- [x] Paid bookings reserve seats and redirect to Stripe Checkout with correct quantities and total.
- [x] Free bookings confirm immediately without Stripe.
- [x] Webhooks confirm bookings and issue tickets exactly once (idempotency keys).
- [x] Expired checkouts release reserved seats automatically.
- [x] Concurrency handled with pessimistic DB locks.
- [x] Payment secrets stored in environment variables only.

#### US-09: Organizer Dashboard ✅
*3 pts — Ankita Dan*
- [x] Dashboard lists the organizer's events with title, date, status, capacity, and attendee count.
- [x] Links to each event's details and check-in pages.
- [x] Organizers can only view and manage their own events.
- [x] Organizer sales dashboard shows confirmed revenue and tier breakdown.
- [x] Reserved seats from pending bookings shown separately from confirmed sales.

#### US-17: Attendee Cancels a Pending Checkout ✅
*2 pts — Ankita Dan*
- [x] Cancel checkout button on the pending booking page for `pending_payment` bookings.
- [x] Cancellation expires the Stripe Checkout Session before marking the booking cancelled.
- [x] Reserved seats released immediately, triggering waitlist promotion.
- [x] If Stripe expiration fails, booking stays pending and an error is shown.
- [x] Only the booking owner can cancel their pending checkout.

#### US-19: Admin Access Request and Promotion ✅
*2 pts — Yash Jugade*
- [x] A visitor can request admin access with name, email, reason, and password.
- [x] Required fields, email format, duplicate requests, and existing accounts are validated.
- [x] Only the designated administrator can approve or reject requests.
- [x] Approval creates an admin account; rejection grants no access.
- [x] RSpec and Cucumber cover validation, authorization, approval, and rejection.

#### US-20: Sudo Role with Access to All Workspaces ✅
*3 pts — Yash Jugade*
- [x] Sudo user role exists and can be seeded locally via `SUDO_EMAIL` and `SUDO_PASSWORD`.
- [x] Sudo users see workspace navigation links for Admin, Attendee, and Organizer.
- [x] Sudo users pass all relevant workspace access guards.
- [x] Organizer event management scoped to events owned by the sudo account.
- [x] Regular admins, organizers, and attendees cannot access sudo workspace links.
- [x] RSpec and Cucumber tests cover workspace access and authorization.

#### US-11: Waitlist for Sold-Out Tiers ✅
*2 pts — Varsha Goalla*
- [x] Join waitlist button on sold-out tiers for attendee accounts.
- [x] Waitlist ordered by join time (FIFO). One active slot per user per tier.
- [x] Attendee can leave the waitlist at any time.
- [x] Free tier: next waiting attendee receives a confirmed ticket immediately when a seat opens.
- [x] Paid tier: 35-minute pending payment reservation created; banner with checkout button shown site-wide.
- [x] Expired paid reservation abandons the entry and promotes the next person.
- [x] Event page seat count updates live when a waitlisted attendee takes a seat.

#### US-13: Attendee Cancels a Confirmed Ticket ✅
*3 pts — Varsha Goalla*
- [x] Cancel button on each individual ticket in My Tickets when event is future, ticket not checked in, booking confirmed.
- [x] Paid tickets trigger a partial Stripe refund before any seat is released; if Stripe fails, cancellation is aborted.
- [x] Free tickets cancel immediately with no Stripe call.
- [x] Cancelling decrements `tickets_sold` on the tier, releasing the seat.
- [x] Cancelled tickets show a "Cancelled" badge; QR code and cancel button hidden.
- [x] If the last active ticket in a booking is cancelled, the booking flips to cancelled.
- [x] Seat count updates live for all viewers without a page reload.

#### US-12: Organizer Uploads Venue Booking Proof for Admin Review ✅
*2 pts — Darsh Tulsiyan*
- [x] Organizer can upload a PDF, JPG, or PNG up to 10 MB as venue booking proof.
- [x] Submission sets the event to Pending Review.
- [x] Only the organizer and admins can access the document.
- [x] Admin approval publishes the event; rejection requires a reason and keeps it hidden.
- [x] Organizer can replace the document and resubmit after rejection.

#### US-18: Recommender System — Similar Events ✅
*3 pts — Darsh Tulsiyan*
- [x] Event detail page shows up to 4 similar approved future events.
- [x] Excludes the current event and all past events.
- [x] Ranked by shared attributes (tags, category, venue city, organizer), then by date.
- [x] Visible to both logged-in attendees and unauthenticated visitors.
- [x] Section hidden when fewer than 2 similar events exist.

---

## Summary

| Sprint | Stories | Points | Status |
|---|---|---|---|
| Sprint 1 | US-01, US-02, US-03, US-04, US-05, US-07, US-08, US-10 | 30 | ✅ All done |
| Sprint 2 | US-06, US-09, US-11, US-12, US-13, US-14, US-15, US-16, US-17, US-18, US-19, US-20 | 30 | ✅ All done |
| **Total** | **20 stories** | **60** | **✅ Complete** |
