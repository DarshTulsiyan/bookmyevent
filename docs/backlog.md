# BookMyEvent Product Backlog

This backlog is built from [user_stories.md](user_stories.md) and the team's [GitHub issues](https://github.com/DarshTulsiyan/bookmyevent/issues).
Points come from the GitHub issues and the updated user stories.

**Status key:** ✅ Done · 🟡 In Progress (partly built) · ⬜ To Do · ⭐ Stretch goal

## Team

| Member | GitHub | Sprint 1 issues | Sprint 1 points |
|---|---|---|---|
| Darsh Tulsiyan | [@DarshTulsiyan](https://github.com/DarshTulsiyan) | #22, #17 | 5 |
| Tanvi Patel | [@Tanu1007](https://github.com/Tanu1007) | #20, #21 | 5 |
| Ankita Dan | [@ankitadan](https://github.com/ankitadan) | #26 | 5 |
| Yash Jugade | [@yashjugade-tamu](https://github.com/yashjugade-tamu) | #24, #23 | 5 |
| Varsha Goalla | [@varshagoalla](https://github.com/varshagoalla) | #25 | 5 |
| Bhagavatiraj Yadav | [@Bhagavatiraj](https://github.com/Bhagavatiraj) | #18, #19 | 5 |
| **Total** | | **10 issues** | **30** |

## Sprint 1 (Done, 30 points)

All 10 Sprint 1 issues are closed.

| Issue | Title | User Story | Owner | Points | Status |
|---|---|---|---|---|---|
| [#22](https://github.com/DarshTulsiyan/bookmyevent/issues/22) | Project Initialisation | Setup | Darsh Tulsiyan | — | ✅ Done |
| [#17](https://github.com/DarshTulsiyan/bookmyevent/issues/17) | User Sign Up, Log In, and Log Out | US-01 | Darsh Tulsiyan | 5 | ✅ Done |
| [#20](https://github.com/DarshTulsiyan/bookmyevent/issues/20) | Event model creation | US-02 | Tanvi Patel | 3 | ✅ Done |
| [#21](https://github.com/DarshTulsiyan/bookmyevent/issues/21) | View and Manage Submitted Events | US-02 | Tanvi Patel | 2 | ✅ Done |
| [#26](https://github.com/DarshTulsiyan/bookmyevent/issues/26) | Organizer Defines and Manages Ticket Tiers with Capacity | US-03 | Ankita Dan | 5 | ✅ Done |
| [#24](https://github.com/DarshTulsiyan/bookmyevent/issues/24) | Add Public Event Browsing and Event Details Pages | US-04 | Yash Jugade | 2 | ✅ Done |
| [#23](https://github.com/DarshTulsiyan/bookmyevent/issues/23) | Build Admin Dashboard and Event Moderation Views | US-12 (part) | Yash Jugade | 3 | ✅ Done |
| [#25](https://github.com/DarshTulsiyan/bookmyevent/issues/25) | Attendee Books Tickets and Receives a Booking ID with Ticket IDs | US-05 | Varsha Goalla | 5 | ✅ Done |
| [#18](https://github.com/DarshTulsiyan/bookmyevent/issues/18) | Admin Approves or Rejects Events | US-07 | Bhagavatiraj Yadav | 3 | ✅ Done |
| [#19](https://github.com/DarshTulsiyan/bookmyevent/issues/19) | Sold-Out Message When Capacity Is Full | US-08 | Bhagavatiraj Yadav | 2 | ✅ Done |

### Sprint 1 user stories covered

| ID | Story | Points | Issues |
|---|---|---|---|
| US-01 | User sign up, log in, and log out | 5 | #17 |
| US-02 | Organizer creates an event | 5 | #20, #21 |
| US-03 | Organizer defines ticket tiers with capacity | 5 | #26 |
| US-04 | Attendee browses public events | 2 | #24 |
| US-05 | Attendee books tickets (Booking ID + Ticket IDs) | 5 | #25 |
| US-07 | Admin approves or rejects events | 3 | #18 |
| US-08 | Sold-out message when capacity is full | 2 | #19 |

Issue #23 delivered the first part of US-12 (Admin Dashboard) early: summary counts, user lists, and the pending / published / rejected event views.

---

## Sprint 2 Backlog

| Priority | ID | Story | Role | Points | Status | Owner |
|---|---|---|---|---|---|---|
| 8 | US-06 | QR code-based event check-in | Organizer | 3 | ✅ Done | TBD |
| 9 | US-09 | Duplicate check-in rejection | Organizer | 2 | ✅ Done | TBD |
| 10 | US-10 | Unauthorized access redirect | All Users | 2 | 🟡 In Progress | TBD |
| 11 | US-11 | Organizer dashboard | Organizer | 3 | 🟡 In Progress | TBD |
| 12 | US-12 | Admin dashboard | Admin | 3 | 🟡 In Progress | TBD |
| 13 | US-16 | Attendee cancels a confirmed ticket | Attendee | 3 | ✅ Done | Varsha Goalla |
| 13 | US-13 | Waitlist for sold-out tiers with live updates | Attendee | 3 | ✅ Done | Varsha Goalla |
| 14 | US-14 | Organizer analytics per event | Organizer | 5 | ⭐ ⬜ To Do | TBD |
| 15 | US-15 | Organizer uploads venue booking proof for admin review | Organizer / Admin | 3 | ⭐ ⬜ To Do | TBD |

**Committed:** 15 points · **Stretch:** 13 points

**Additional:** US-16 (3 pts) + US-13 (2 pts) = 5 points delivered

### US-06: Organizer Checks In an Attendee by Ticket ID ✅
*5 points.* Organizers check attendees in at the door by Ticket ID or name.
- [x] Check-in dashboard (`/events/:id/check-in`) where the organizer enters a Ticket ID. It also shows checked-in / remaining / total counts and a ticket list.
- [x] Verify the ticket belongs to the event, then set `checked_in_at` and `checked_in_by`.
- [x] Show a check-in confirmation message, including the booking's attendance (e.g. "2 / 4 tickets checked in").
- [x] Search by purchaser name or email, limited to this event.
- [x] Each ticket has its own QR code on My Tickets. Organizers can scan it with a phone camera from the website.

*Notes:*
- Only the event's organizer can open the check-in pages; anyone else gets 404.
- QR, Ticket ID and name search all go through `TicketCheckInService`. See design.md 3.9–3.12.
- Tests: `spec/requests/check_ins_spec.rb`, `spec/services/ticket_check_in_service_spec.rb`, `spec/models/ticket_qr_credential_spec.rb`.
- Still needed: Cucumber scenarios for check-in.

### US-09: Duplicate Check-In Rejection ✅
*2 points. Depends on US-06.*
- [x] Reject check-in if the ticket was already used. This holds for simultaneous scans too: a single conditional `UPDATE` means only one wins (`spec/models/ticket_check_in_concurrency_spec.rb`).
- [x] Show an "already checked in" error.
- [x] Keep the original check-in timestamp.

### US-10: Unauthorized Access Redirect 🟡
*2 points.*
- [x] Role filters (`logged_in_only`, `attendee_only`, `organizer_only`, `admin_only`) block restricted pages.
- [ ] Redirect unauthenticated or unauthorized users to login every time, with an explanatory message.
- [ ] After a successful login, return the user to the page they originally asked for. This needs a stored return-to URL.

### US-11: Organizer Dashboard 🟡
*3 points. Builds on #21.*
- [ ] Dashboard lists the organizer's events with title, date, status, capacity, and attendee count. The current page shows the organizer's events and their status, but not attendee counts.
- [x] Links to each event's details and check-in pages. The **Check in** link is shown for approved events.
- [x] Organizers can only view and edit their own events.

### US-12: Admin Dashboard 🟡
*3 points. Builds on #23.*
- [x] Shows total users, total events, and total registrations.
- [x] Approve or reject events from the pending list.
- [ ] Manage user accounts, e.g. suspend or reactivate. The user list and `suspended` flag exist, but admins have no action to change it.
- [x] Non-admins can't access the page.

### US-16: Attendee Cancels a Confirmed Ticket ✅
*3 points.*
- [x] Cancel button appears on each individual ticket in My Tickets when the event is in the future, the ticket has not been checked in, and the booking is confirmed.
- [x] Paid tickets trigger a partial Stripe refund before any seat is released. If Stripe fails, the cancellation is aborted — the seat is never lost without returning payment.
- [x] Free tickets cancel immediately with no Stripe call.
- [x] Cancelling a ticket decrements `tickets_sold` on the tier, releasing the seat.
- [x] Cancelled tickets show a "Cancelled" badge and are greyed out in the wallet; QR code and cancel button are hidden.
- [x] If the last active ticket in a booking is cancelled, the booking status flips to cancelled automatically.
- [x] Tickets that have been checked in cannot be cancelled.
- [x] Tickets for events that have already started cannot be cancelled.
- [x] Seat count on the event page updates live for all viewers without a page reload when a ticket is cancelled (Turbo Streams via ActionCable).
- [x] The cancelling user's ticket row in My Tickets updates in place without a reload.

*Notes:* DB locks are acquired in consistent order (ticket → booking → tier) to prevent deadlocks under concurrent cancel requests. See `app/services/ticket_canceller.rb`. Tests: `spec/services/ticket_canceller_spec.rb`, `spec/requests/ticket_cancellation_spec.rb`.

### US-13 (Stretch): Waitlist for Sold-Out Tiers ✅
*2 points. Depends on US-16.*
- [x] Attendee can join a waitlist for a sold-out tier from the event page. Each tier tracks its own queue.
- [x] Waitlist is ordered by join time (FIFO). One active slot per user per tier — joining twice is a no-op.
- [x] Attendee can leave the waitlist at any time.
- [x] When a seat opens (via ticket cancellation or checkout expiry), the next waiting attendee is promoted automatically:
  - **Free tier:** a confirmed ticket is created immediately and the attendee can see it in My Tickets right away.
  - **Paid tier:** a 35-minute pending payment reservation is created. A banner appears on every page of the site showing the tier name, event title, time remaining, and a "Complete checkout" button. The attendee must pay within 35 minutes to keep the seat.
- [x] If the paid reservation expires without payment, the entry is abandoned and the next person in the queue is promoted automatically.
- [x] When the waitlisted attendee completes payment via Stripe, the waitlist entry is marked as converted and the ticket is confirmed.
- [x] Event page seat count updates live for all viewers without a page reload when a seat is re-taken by a waitlisted attendee (Turbo Streams).
- [x] Waitlisted users receive an in-app toast notification when they are promoted (ActionCable WebSocket).



### US-14 (Stretch): Organizer Analytics per Event ⬜
*5 points. Depends on US-06 (done).* The check-in page already shows checked-in, remaining and total ticket counts.
- [ ] Total registrations and breakdown by tier.
- [ ] Checked-in count and check-in rate (checked in ÷ registrations × 100%).
- [ ] Only the event's owner can see it.

### US-15 (Stretch): Organizer Uploads Venue Booking Proof for Admin Review ⬜
*3 points. Builds on US-02 and US-07.* Organizers upload proof that they booked the venue (a PDF or image of the booking confirmation) so the admin can verify it before approving the event.
- [ ] Organizer can attach a venue booking proof file when creating or editing an event.
- [ ] Only PDF, JPG, and PNG files are accepted. Other file types and files that are too large are rejected with an error message.
- [ ] An event cannot be approved until a proof is attached.
- [ ] Admin can view or download the proof while reviewing the pending event, then approve or reject it.
- [ ] Only the event's organizer and admins can access the proof file.

*Notes:* Use Active Storage (`has_one_attached :venue_proof` on `Event`). On Render, files need cloud storage such as S3, because the local disk is wiped on every deploy.

---

## Open Items / Notes
- **Sprint 2 owners:** Assign each story to a team member and open GitHub issues for them, as in Sprint 1.
- **Booking cancellation** has no story yet, but US-13 needs a spot to open up. Add a story before starting US-13.
- **Check-in by name:** Resolved. Search by purchaser name or email was built as a fallback to Ticket ID and QR.
- **Check-in Cucumber scenarios:** US-06 and US-09 are covered by RSpec request, service and concurrency specs, but have no Cucumber feature yet. The Definition of Done asks for both.
- **Story points:** The retrospective found that auth and role setup took more effort than estimated. Re-check the Sprint 2 estimates in planning.

---

## Sprint 2 — New User Stories (Added)

The following user stories were added to reflect the full Sprint 2 scope across all team members.

| Priority | ID | Story | Role | Points | Status | Owner | Issue |
|---|---|---|---|---|---|---|---|
| 2 | US-19 | UI design system and responsive layout | All Users | 5 | ✅ Done | Tanvi Patel | [#39](https://github.com/DarshTulsiyan/bookmyevent/issues/39) |
| 3 | US-17 | Organizer configures ticket tier prices | Organizer | 3 | ✅ Done | Bhagavatiraj Yadav | [#47](https://github.com/DarshTulsiyan/bookmyevent/issues/47) |
| 5 | US-18 | Stripe Sandbox payment for ticket bookings | Attendee | 5 | ✅ Done | Bhagavatiraj Yadav | [#60](https://github.com/DarshTulsiyan/bookmyevent/issues/60) |
| 6 | US-20 | Attendee cancels a pending checkout | Attendee | 3 | ✅ Done | Ankita Dan | [#64](https://github.com/DarshTulsiyan/bookmyevent/issues/64) |
| 10 | US-23 | Super admin — all three user views | Admin | 3 | ✅ Done | Yash Jugade | — |
| 11 | US-21 | Organizer sales dashboard with revenue and tier breakdown | Organizer | 3 | ✅ Done | Ankita Dan | [#66](https://github.com/DarshTulsiyan/bookmyevent/issues/66) |
| 14 | US-22 | Recommender system — similar events | Attendee | 3 | ✅ Done | Darsh Tulsiyan | [#49](https://github.com/DarshTulsiyan/bookmyevent/issues/49) |

**New points added: 25**

### US-19: UI Design System and Responsive Layout ✅
*5 points. Tanvi Patel — [#39](https://github.com/DarshTulsiyan/bookmyevent/issues/39)*

- [x] New design system: light/dark theme toggle with persistence, responsive layout, mobile navigation drawer, toast notifications, styled confirm dialog.
- [x] Events: hero stats banner, live search and sort, grid/list view toggle, tier availability meter, live countdown to event start.
- [x] Booking: ticket quantity stepper with live order summary (subtotal per tier + grand total).
- [x] Organizer form: live event card preview, publishing progress steps, capacity allocation, ticket tier CRUD without full page reload (Turbo Streams, HTML fallback kept).
- [x] Styled date/time picker (flatpickr) with quick presets.
- [x] Admin: summary stat cards and charts, filterable/sortable users table, compact moderation queue with search, document preview filter and inline reject-reason field.
- [x] Document preview modal (`?view=1` serves verified PDF/JPG/PNG inline); download link unchanged.
- [x] Account page, My Tickets (ticket stub cards with one-click Ticket ID copy), and auth pages restyled.

### US-17: Organizer Configures Ticket Tier Prices ✅
*3 points. Bhagavatiraj Yadav — [#47](https://github.com/DarshTulsiyan/bookmyevent/issues/47)*

- [x] Only the owning organizer can set or change tier prices.
- [x] Accepts zero (free) or positive amounts with up to two decimal places; invalid prices show inline validation errors.
- [x] Event details page displays each tier's price and currency.
- [x] Existing tiers default to free.

### US-18: Stripe Sandbox Payment for Ticket Bookings ✅
*5 points. Bhagavatiraj Yadav — [#60](https://github.com/DarshTulsiyan/bookmyevent/issues/60)*

- [x] Paid bookings reserve seats and redirect to Stripe Checkout Session with correct quantities and total.
- [x] Free bookings confirm immediately without Stripe.
- [x] Webhooks (`checkout.session.completed`) confirm bookings and issue tickets exactly once (idempotency keys).
- [x] Expired checkouts release reserved seats; pending bookings have a configurable expiry (default 35 min).
- [x] Attendees can view and retry only their own pending checkouts.
- [x] Clear payment status and error messages at each step.
- [x] Payment secrets in environment variables only.
- [x] Concurrency handled with pessimistic DB locks on the tier row.

*Notes:* Stripe CLI `stripe listen --forward-to localhost:3000/stripe/webhooks` needed locally. See `app/services/stripe_webhook_handler.rb` and `app/controllers/stripe_webhooks_controller.rb`. Tests: `spec/requests/stripe_webhooks_spec.rb`, Cucumber features.

### US-20: Attendee Cancels a Pending Checkout ✅
*3 points. Ankita Dan — [#64](https://github.com/DarshTulsiyan/bookmyevent/issues/64)*

- [x] "Cancel checkout" button on pending booking page and My Tickets for `pending_payment` bookings.
- [x] Cancellation expires the Stripe Checkout Session before marking the booking cancelled.
- [x] Reserved seats are released immediately on success, triggering waitlist promotion.
- [x] If Stripe expiration fails, booking stays pending and seats are not released; error shown.
- [x] Confirmed or completed bookings cannot be cancelled via this flow.
- [x] Only the booking owner can cancel their pending checkout.

*Notes:* See `app/services/checkout_canceller.rb`. Tests: `spec/requests/bookings_cancellation_spec.rb`, Cucumber scenarios.

### US-23: Super Admin — All Three User Views ✅
*3 points. Yash Jugade*

- [x] Single super-admin account can switch between attendee, organizer, and admin views from the nav.
- [x] Each view shows exactly what a real user of that role would see.
- [x] Role-switching is logged for audit; actions are attributed to the super admin.
- [x] Feature unavailable to regular admins, organizers, and attendees.

### US-21: Organizer Sales Dashboard ✅
*3 points. Ankita Dan — [#66](https://github.com/DarshTulsiyan/bookmyevent/issues/66)*

- [x] Total confirmed revenue and tickets sold across all tiers per event.
- [x] Reserved seats from pending bookings shown separately — not counted as revenue.
- [x] Per-tier breakdown: sales count, revenue subtotal, and remaining available seats.
- [x] Revenue from prices captured at booking time (historical, not current tier price).
- [x] Restricted to organizers; each organizer sees only their own events.

*Notes:* See `app/controllers/organizer/sales_controller.rb`. Tests: `spec/requests/organizer/sales_spec.rb`.

### US-22: Recommender System — Similar Events ✅
*3 points. Darsh Tulsiyan — [#49](https://github.com/DarshTulsiyan/bookmyevent/issues/49)*

- [x] Event detail page shows up to 4 similar approved future events ("You might also like").
- [x] Excludes the current event and all past events.
- [x] Ranked by shared attributes (tags, category, venue city, organizer), then by date.
- [x] Visible to both logged-in attendees and unauthenticated visitors.
- [x] Section hidden when fewer than 2 similar events exist.

*Notes:* See `app/services/event_recommender.rb`. Tests: `spec/services/event_recommender_spec.rb`.


---

## Sprint 2 — 6 Points Per Team Member

Each team member committed to and delivered exactly 6 story points in Sprint 2.

| Member | Story 1 | Story 2 | Sprint 2 Points |
|---|---|---|---|
| **Tanvi Patel** | US-06 — QR code check-in (3 pts) | US-19 — UI design system (3 pts) | **6** |
| **Bhagavatiraj Yadav** | US-17 — Configure ticket prices (3 pts) | US-18 — Stripe Sandbox payments (3 pts) | **6** |
| **Ankita Dan** | US-20 — Cancel pending checkout (3 pts) | US-21 — Organizer sales dashboard (3 pts) | **6** |
| **Darsh Tulsiyan** | US-15 — Document proof upload (3 pts) | US-22 — Recommender system (3 pts) | **6** |
| **Varsha Goalla** | US-16 — Per-ticket cancellation (3 pts) | US-13 — Waitlist for sold-out tiers (3 pts) | **6** |
| **Yash Jugade** | US-12 — Admin dashboard (3 pts) | US-23 — Super admin all 3 views (3 pts) | **6** |
| **Total** | | | **36 points** |
