# BookMyEvent User Stories

## Project Overview

* **App Name:** BookMyEvent
* **Team:** Team Earth (Darsh Tulsiyan, Varsha Goalla, Ankita Dan, Tanvi Patel, Bhagavatiraj Yadav, Yash Jugade)
* **Tech Stack:** Ruby on Rails, PostgreSQL

## User Stories

### US-01: User Sign Up, Log In, and Log Out

* **Priority:** 1 | **Points:** 5 | **Sprint:** 1 | **Role:** All Users | **Owner:** Darsh Tulsiyan
* **User Story:** As a user, I want to create an account, log in, and log out securely so that I can access features specific to my role.
* **Acceptance Criteria:**
  * System allows sign up with valid details and role selection (Attendee, Organizer, Admin).
  * System allows login with valid credentials.
  * System grants access to role-appropriate features.
  * System allows secure log out to end session.

### US-02: Organizer Creates an Event

* **Priority:** 2 | **Points:** 5 | **Sprint:** 1 | **Role:** Organizer | **Owner:** Tanvi Patel
* **User Story:** As an organizer, I want to create an event with title, description, venue, date, and capacity so that it can be submitted for approval.
* **Acceptance Criteria:**
  * Organizer enters title, description, venue, date, and total capacity.
  * System assigns a unique Event ID.
  * System sets event status to pending approval.

### US-03: Organizer Defines Ticket Tiers with Capacity

* **Priority:** 3 | **Points:** 5 | **Sprint:** 1 | **Role:** Organizer | **Owner:** Ankita Dan
* **User Story:** As an organizer, I want to define ticket tiers with separate capacities so that I can offer options without exceeding overall event capacity.
* **Acceptance Criteria:**
  * Organizer sets tier names and individual capacities (e.g., General Admission, VIP).
  * System assigns a unique ID to each tier.
  * System ensures total tier capacities do not exceed total event capacity.

### US-04: Attendee Browses Public Events

* **Priority:** 4 | **Points:** 2 | **Sprint:** 1 | **Role:** Attendee / Visitor | **Owner:** Yash Jugade
* **User Story:** As an attendee, I want to browse approved public events so that I can view event details and available spots.
* **Acceptance Criteria:**
  * System displays approved public events with title, date, venue, and available spots.
  * User can click an event to view full details.
  * Pending and rejected events are hidden from the public.

### US-05: Attendee Books Tickets and Receives a Booking ID with Ticket IDs

* **Priority:** 5 | **Points:** 5 | **Sprint:** 1 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to book one or more tickets across the tiers of an event in a single booking so that I receive one Booking ID with a unique numeric Ticket ID for every seat.
* **Acceptance Criteria:**
  * Attendee selects quantities for one or more available tiers and books an approved event.
  * System creates one booking with a unique numeric Booking ID.
  * System creates one ticket per seat, each with a unique numeric Ticket ID, linked to the booking.
  * System decrements available capacity for each selected tier.
  * If any selected tier lacks enough seats, nothing is booked and an error is shown.
  * My Tickets displays each booking with its Booking ID and all its Ticket IDs.

### US-06: Organizer Checks In an Attendee by Ticket ID

* **Priority:** 8 | **Points:** 3 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Tanvi Patel
* **User Story:** As an organizer, I want to check in attendees at the door using their Ticket ID or name so that I can verify entry.
* **Acceptance Criteria:**
  * Organizer enters Ticket ID on check-in dashboard.
  * System verifies ticket belongs to the event and marks as checked in with timestamp.
  * System displays check-in confirmation message.
  * Organizer can also search the purchaser's name or email. Results only show tickets for this event.
  * Each ticket has its own QR code that the organizer can scan with a phone camera. Checking in one ticket never checks in the rest of its booking.
  * Only the event's organizer can open the check-in page or check tickets in.

### US-07: Admin Approves or Rejects Events

* **Priority:** 7 | **Points:** 3 | **Sprint:** 1 | **Role:** Admin | **Owner:** Bhagavatiraj Yadav
* **User Story:** As an admin, I want to approve or reject submitted events so that only valid events are published.
* **Acceptance Criteria:**
  * Admin reviews pending events and sets status to approved or rejected.
  * Approved events become visible on public listing.
  * Rejected events remain hidden.

### US-08: Sold-Out Message When Capacity Is Full

* **Priority:** 6 | **Points:** 2 | **Sprint:** 1 | **Role:** Attendee | **Owner:** Bhagavatiraj Yadav
* **User Story:** As an attendee, I want to see a clear "Sold Out" message when an event or tier is full so that I cannot register for full events.
* **Acceptance Criteria:**
  * System blocks registration when capacity reaches 0.
  * System displays clear "Sold Out" error message.
  * No ticket or registration record is created.

### US-09: Duplicate Check-In Rejection

* **Priority:** 9 | **Points:** 2 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Tanvi Patel
* **User Story:** As an organizer, I want duplicate check-in attempts to be rejected so that tickets cannot be reused.
* **Acceptance Criteria:**
  * System rejects check-in if ticket was already used.
  * System shows error message stating ticket is already checked in.
  * Original check-in record and timestamp are preserved.
  * If the same ticket is scanned on two devices at the same moment, only one check-in succeeds.

### US-10: Unauthorized Access Redirect

* **Priority:** 10 | **Points:** 2 | **Sprint:** 2 | **Role:** All Users | **Owner:** Darsh Tulsiyan
* **User Story:** As a user, I want restricted pages to block unauthorized access so that my role privileges are protected.
* **Acceptance Criteria:**
  * Unauthenticated or unauthorized user accessing restricted route is redirected to login.
  * System displays explanatory message.
  * User is returned to target page upon logging in with correct credentials.

### US-11: Organizer Dashboard

* **Priority:** 11 | **Points:** 3 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Ankita Dan
* **User Story:** As an organizer, I want a dashboard of my events so that I can track registrations and manage check-ins.
* **Acceptance Criteria:**
  * Dashboard lists organizer's events with title, date, status, capacity, and attendee count.
  * Organizer can open event details and check-in pages.
  * Organizer cannot view or manage other organizers' events.

### US-12: Admin Dashboard

* **Priority:** 12 | **Points:** 3 | **Sprint:** 2 | **Role:** Admin | **Owner:** Yash Jugade
* **User Story:** As an admin, I want a dashboard showing system statistics and moderation queues so that I can manage the platform.
* **Acceptance Criteria:**
  * Dashboard displays total users, total events, and total registrations.
  * Admin can approve/reject events and manage user accounts.
  * Non-admins cannot access this page.

### US-16: Attendee Cancels a Confirmed Ticket

* **Priority:** 13 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to cancel an individual confirmed ticket before the event starts so that I can release my seat and receive a refund if I paid for it.
* **Acceptance Criteria:**
  * A Cancel button appears on each individual ticket in My Tickets when the event is in the future, the ticket has not been checked in, and the booking is confirmed.
  * Paid tickets trigger a partial Stripe refund before any seat is released. If the refund fails, the cancellation is aborted and the seat is not lost.
  * Free tickets cancel immediately with no payment processing.
  * Cancelling a ticket decrements the available seat count for that tier.
  * Cancelled tickets show a "Cancelled" badge in the wallet; the QR code and cancel button are hidden.
  * If the last active ticket in a booking is cancelled, the booking is automatically cancelled too.
  * Tickets that have been checked in cannot be cancelled.
  * Tickets for events that have already started cannot be cancelled.
  * The seat count on the event page updates live for all viewers without a page reload when a ticket is cancelled.

### US-13: Waitlist for Sold-Out Tiers

* **Priority:** 14 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to join a waitlist for a sold-out ticket tier so that I can get a ticket automatically if one becomes available.
* **Acceptance Criteria:**
  * A "Join waitlist" button appears on sold-out tiers for attendee accounts.
  * The waitlist is ordered by join time (first in, first out). One active slot per user per tier.
  * Attendee can leave the waitlist at any time.
  * When a seat opens on a free tier, the next waiting attendee receives a confirmed ticket immediately and can see it in My Tickets.
  * When a seat opens on a paid tier, the next waiting attendee receives a 35-minute seat reservation. A banner appears on every page of the site with a "Complete checkout" button. The attendee must pay within 35 minutes to keep the seat.
  * If the paid reservation expires without payment, the next person in the queue is promoted automatically.
  * When the waitlisted attendee completes payment, the ticket is confirmed and the waitlist entry is marked as converted.
  * The event page seat count updates live for all viewers without a page reload when a seat is taken by a waitlisted attendee.
  * Waitlisted users receive an in-app notification when they are promoted.

### US-14 (Stretch): Organizer Analytics per Event

* **Priority:** 14 | **Points:** 5 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Yash Jugade
* **User Story:** As an organizer, I want to view analytics for my events so that I can measure attendance rate.
* **Acceptance Criteria:**
  * Displays total registrations and tier breakdown.
  * Displays checked-in count and check-in percentage ($\text{Check-in Rate} = \frac{\text{Checked-in}}{\text{Registrations}} \times 100\%$).
  * Accessible only by event owner.

### US-15: Organizer Uploads Venue Booking Proof for Admin Review

* **Priority:** 15 | **Points:** 3 | **Sprint:** 2 | **Role:** Organizer / Admin | **Owner:** Darsh Tulsiyan
* **User Story:** As an organizer, I want to upload proof that I have booked the venue (a PDF or image of the booking confirmation) when I submit an event so that the admin can verify it before approving the event.
* **Acceptance Criteria:**
  * Organizer can attach a venue booking proof file when creating or editing an event.
  * System accepts only PDF, JPG, and PNG files and rejects other file types and files that are too large, with an error message.
  * An event cannot be approved until a venue booking proof is attached.
  * Admin can view or download the attached proof while reviewing the pending event, then approve or reject it.
  * Only the event's organizer and admins can access the proof file.

### US-17: Organizer Configures Ticket Tier Prices

* **Priority:** 3 | **Points:** 3 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Bhagavatiraj Yadav
* **Issue:** [#47](https://github.com/DarshTulsiyan/bookmyevent/issues/47)
* **User Story:** As an organizer, I want to set a price for each ticket tier so that attendees can see the cost and pay the correct amount before booking.
* **Acceptance Criteria:**
  * Only the owning organizer can set or change tier prices.
  * Prices accept zero (free) or positive amounts with at most two decimal places.
  * Invalid prices (negative, non-numeric) display inline validation errors.
  * Event details page displays each tier's price and currency clearly.
  * Existing tiers default to free (price = 0) if no price is set.
  * Price changes on a draft event take effect immediately; price changes after tickets have been sold are blocked.

---

### US-18: Stripe Sandbox Payment for Ticket Bookings

* **Priority:** 5 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Bhagavatiraj Yadav
* **Issue:** [#60](https://github.com/DarshTulsiyan/bookmyevent/issues/60)
* **User Story:** As an attendee, I want to pay for my selected tickets through Stripe Sandbox so that I can complete a realistic checkout and receive my tickets only after successful payment.
* **Acceptance Criteria:**
  * Selecting paid tickets creates a pending booking that reserves the seats and redirects to a Stripe Checkout Session with the correct quantities and total.
  * Free bookings skip Stripe entirely and confirm immediately.
  * Stripe webhooks (`checkout.session.completed`) confirm the booking and issue one ticket per seat exactly once, using idempotency keys to prevent duplicates.
  * Pending bookings have a configurable expiry (default 35 minutes). An expired checkout releases all reserved seats automatically.
  * Attendees can view their pending bookings and retry checkout from My Tickets.
  * Confirmed and completed bookings cannot be re-paid.
  * Only the booking owner can access or retry their own checkout.
  * Clear payment status and error messages are shown at each step (pending, expired, failed, confirmed).
  * Payment secrets (Stripe publishable key, secret key, webhook signing secret) are stored in environment variables and never hard-coded.
  * Automated RSpec and Cucumber tests cover the checkout creation, webhook handling, and seat-release on expiry flows.
  * Concurrency is handled with pessimistic DB locks so two simultaneous bookings of the last seat never both succeed.

---

### US-19: UI Design System and Responsive Layout

* **Priority:** 2 | **Points:** 3 | **Sprint:** 2 | **Role:** All Users | **Owner:** Tanvi Patel
* **Issue:** [#39](https://github.com/DarshTulsiyan/bookmyevent/issues/39)
* **User Story:** As a user, I want a polished, responsive interface with consistent light and dark themes so that I can use BookMyEvent comfortably on any device.
* **Acceptance Criteria:**
  * A new design system is applied site-wide: light/dark theme toggle with user preference persisted, responsive layout that works on mobile and desktop, mobile navigation drawer, toast notifications for success and error feedback, and a styled confirm dialog replacing the browser default.
  * Event listing: hero stats banner, live search with instant filtering, sort by date or availability, grid/list view toggle, tier availability meter, and a live countdown to event start.
  * Event booking: ticket quantity stepper with live order summary showing subtotal per tier and grand total.
  * Organizer event form: live event card preview, publishing progress steps, capacity allocation with real-time validation, ticket tier rows that can be added, updated, and deleted without a full page reload (Turbo Streams, with HTML fallback).
  * Date/time fields use a styled picker (flatpickr) with quick presets (today, this weekend, next week).
  * Admin panel: summary stat cards and charts, filterable and sortable users table, compact moderation queue with search, document preview filter, sort controls, and inline reject-reason field.
  * Authorization documents can be previewed in a modal (`?view=1` serves verified PDF, JPG, PNG inline); the download link is unchanged.
  * Account, My Tickets (ticket stub cards with one-click copy of Ticket ID), and auth pages are restyled to match the design system.
  * All pages pass WCAG AA colour contrast and include appropriate ARIA labels.

---

### US-20: Attendee Cancels a Pending Checkout

* **Priority:** 6 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Ankita Dan
* **Issue:** [#64](https://github.com/DarshTulsiyan/bookmyevent/issues/64)
* **User Story:** As an attendee, I want to cancel a pending checkout to abandon my reservation and immediately release the reserved seats to other users.
* **Acceptance Criteria:**
  * A "Cancel checkout" button appears on the pending booking page and My Tickets for any booking in `pending_payment` status.
  * Clicking cancel expires the associated Stripe Checkout Session before marking the booking as cancelled.
  * Reserved seats are released immediately after successful cancellation so other attendees (or waitlisted users) can claim them.
  * If the Stripe session expiration fails, the booking remains in `pending_payment` and the seats are not released; an error message is shown.
  * Confirmed or completed bookings cannot be cancelled through this flow (they go through the per-ticket cancellation flow, US-16).
  * Only the booking owner can cancel their own pending checkout.
  * Cancellation is covered by RSpec service specs and Cucumber scenarios.

---

### US-21: Organizer Views Sales Dashboard with Revenue and Tier Breakdown

* **Priority:** 11 | **Points:** 3 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Ankita Dan
* **Issue:** [#66](https://github.com/DarshTulsiyan/bookmyevent/issues/66)
* **User Story:** As an organizer, I want a sales dashboard for each of my events so that I can track confirmed ticket sales, reserved seats, and revenue broken down by ticket tier.
* **Acceptance Criteria:**
  * Dashboard shows total confirmed revenue and total tickets sold across all tiers for each event.
  * Reserved seats from pending bookings are displayed separately from confirmed sales and are not counted as revenue.
  * Each ticket tier is listed with its own ticket sales count, revenue subtotal, and remaining available seats.
  * Revenue figures are calculated from the prices captured in booking items at the time of booking (not the current tier price, which may have changed).
  * The dashboard is restricted to organizers; attendees and visitors cannot access it.
  * Each organizer can view only their own events' dashboards; they cannot view another organizer's data.
  * The page is covered by RSpec request specs confirming role-based access control.

---

### US-22: Recommender System — Similar Events

* **Priority:** 14 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee / Visitor | **Owner:** Darsh Tulsiyan
* **Issue:** [#49](https://github.com/DarshTulsiyan/bookmyevent/issues/49)
* **User Story:** As an attendee, I want to see similar events when I view an event's detail page so that I can discover other events I might like.
* **Acceptance Criteria:**
  * Event detail page displays a "You might also like" or similar section showing up to 4 recommended approved events.
  * Recommendations exclude the event currently being viewed and exclude past events.
  * Similarity is based on shared attributes such as tags, category, venue city, or organizer, ordered by relevance score then by date.
  * Recommendations are shown to both logged-in attendees and unauthenticated visitors.
  * If fewer than 2 similar events exist, the section is hidden rather than showing a near-empty panel.
  * The recommender logic is covered by unit tests.

---

### US-23: Super Admin — All Three User Views

* **Priority:** 10 | **Points:** 3 | **Sprint:** 2 | **Role:** Admin | **Owner:** Yash Jugade
* **User Story:** As a super admin, I want to be able to impersonate any user role (attendee, organizer, admin) from a single account so that I can test and support all parts of the platform without maintaining separate accounts.
* **Acceptance Criteria:**
  * A super admin account can switch between attendee view, organizer view, and admin view from the navigation without logging out.
  * When viewing as an organizer or attendee, the super admin sees exactly the same pages and data that a real user of that role would see.
  * Actions taken while impersonating a role are attributed to the super admin account, not to any real user.
  * Switching roles is logged for audit purposes.
  * Regular admins, organizers, and attendees cannot access the role-switching feature.
  * All three views — attendee event browsing and booking, organizer event and ticket-tier management, and admin moderation — are accessible and functional via the super admin account.

---

### US-24: Display Event Times in Visitor's Local Timezone

* **Priority:** 4 | **Points:** 1 | **Sprint:** 2 | **Role:** All Users | **Owner:** Tanvi Patel
* **User Story:** As a visitor, I want event dates and times to show in my own timezone so that I do not have to convert server time manually.
* **Acceptance Criteria:**
  * All event date/time displays across the site (event cards, event detail page, My Tickets, admin table, check-in header, recommendations) are shown in the visitor's browser-detected timezone.
  * Conversion happens client-side using the browser's Intl API — no server-side timezone detection or external library needed.
  * A UTC fallback text is embedded as the `<time>` element's datetime attribute for accessibility and no-JS environments.
  * Hovering a date shows the full timezone name (e.g. "India Standard Time") via a tooltip.
  * Works seamlessly with Turbo frame swaps without requiring a full page reload.

---

### US-25: Live Event Search, Sort, and Availability Filters

* **Priority:** 4 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee / Visitor | **Owner:** Tanvi Patel
* **User Story:** As a visitor, I want to search for events by name and filter by date or availability so that I can quickly find events I am interested in.
* **Acceptance Criteria:**
  * Event listing page has a live search input that filters visible event cards instantly as the user types, without a full page reload.
  * Events can be sorted by date (soonest first) or by availability (most seats available first).
  * Events can be toggled between grid view (card layout) and list view (compact rows).
  * Filtering and sorting update the URL so the state can be bookmarked or shared.
  * When no events match the search term, a friendly "No events found" message is shown.
  * Filters persist across page navigations within the same session.

---

### US-26: Concurrency Control — Prevent Double-Booking of the Last Seat

* **Priority:** 5 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Bhagavatiraj Yadav
* **User Story:** As an attendee, I want the system to guarantee that two users cannot both successfully book the last available seat at the same time so that seat counts are always accurate.
* **Acceptance Criteria:**
  * Ticket tier rows are locked with a pessimistic database lock during booking so that concurrent requests are serialized.
  * If a concurrent booking causes a tier's available seats to reach zero between the user's availability check and their booking attempt, the later request returns an error and no ticket is created.
  * The seat count displayed to the user reflects reserved seats from pending checkouts as well as confirmed sales, so the available count is never overstated.
  * The locking mechanism is tested with a concurrent-request spec that fires two simultaneous booking attempts for the last seat and asserts that exactly one succeeds.

---

### US-27: Booking Expiry — Pending Checkouts Auto-Release Seats After Timeout

* **Priority:** 5 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Bhagavatiraj Yadav
* **User Story:** As an attendee, I want pending bookings that I never paid for to expire automatically so that the reserved seats are released for other users.
* **Acceptance Criteria:**
  * Every pending payment booking has an `expires_at` timestamp set at creation (default: 35 minutes from creation).
  * The available seat count calculation excludes bookings whose `expires_at` is in the past, so expired reservations do not block new bookings.
  * When an expired booking is detected (on next access or by background job), its status is set to `expired` and the reserved seats are released.
  * Released seats trigger the waitlist notifier so the next waiting attendee is promoted automatically.
  * The expiry time is configurable via an environment variable.
  * A countdown to expiry is visible to the attendee on the pending booking page.

---

### US-28: Organizer Edits and Republishes an Event

* **Priority:** 3 | **Points:** 2 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Ankita Dan
* **User Story:** As an organizer, I want to edit my event's details after creating it so that I can fix mistakes or update information before or after publication.
* **Acceptance Criteria:**
  * Organizer can edit title, description, venue, date, and ticket tier details from the event edit form.
  * Changes to a published event's date or venue trigger a re-review and set the event back to pending approval.
  * Changes that do not affect core details (description, tier capacity increases) are saved without requiring re-review.
  * Only the event's owning organizer can edit it; other organizers and attendees are redirected away.
  * Ticket tier rows can be added, updated, or deleted inline without a full page reload (Turbo Streams).
  * Reducing a tier's capacity below the number of tickets already sold is blocked with a validation error.

---

### US-29: Attendee Views Booking Confirmation with Itemized Receipt

* **Priority:** 5 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Ankita Dan
* **User Story:** As an attendee, I want to see a booking confirmation page after purchasing tickets so that I have a clear record of what I booked and what I paid.
* **Acceptance Criteria:**
  * After a successful booking (free or paid), the attendee is redirected to a confirmation page showing the booking ID, event name, date, venue, and a line-item breakdown of tickets by tier with quantities, unit prices, and subtotals.
  * The grand total paid is displayed prominently.
  * Free bookings show "Free" rather than a zero amount.
  * The page includes a link to My Tickets so the attendee can view their QR codes.
  * The confirmation page is accessible only to the booking owner; other users are redirected away.
  * The booking ID and confirmation are also visible in My Tickets under the event heading.

---

### US-30: User Profile Management

* **Priority:** 10 | **Points:** 2 | **Sprint:** 2 | **Role:** All Users | **Owner:** Darsh Tulsiyan
* **User Story:** As a registered user, I want to update my name, email, and password from my account page so that I can keep my profile information current.
* **Acceptance Criteria:**
  * Account page shows current name, email, and a form to update each field.
  * Email changes require password confirmation and re-verification if the new email differs.
  * Password changes require the user to enter their current password first.
  * Invalid inputs (blank name, duplicate email, weak password) show inline validation errors.
  * Successful updates show a toast notification and reload the page with updated values.
  * Users cannot change their role from the profile page.

---

### US-31: Admin Views and Searches All Users

* **Priority:** 12 | **Points:** 3 | **Sprint:** 2 | **Role:** Admin | **Owner:** Darsh Tulsiyan
* **User Story:** As an admin, I want to view all registered users in a searchable, sortable table so that I can find and manage specific accounts.
* **Acceptance Criteria:**
  * Admin panel users tab lists all registered accounts with name, email, role, registration date, and status (active / suspended).
  * Admin can search users by name or email with live filtering.
  * Admin can sort the table by name, role, or registration date.
  * Admin can suspend an active account or reactivate a suspended one; suspended users cannot log in and see an explanatory message.
  * Actions are confirmed with a dialog before being applied.
  * Non-admin users cannot access the users management page.

---

### US-32: My Tickets Wallet — Ticket Stubs with QR Codes and Status Badges

* **Priority:** 5 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want a My Tickets page that shows all my bookings as styled ticket stubs with QR codes so that I can easily find and present my tickets at an event.
* **Acceptance Criteria:**
  * My Tickets lists all of the attendee's bookings grouped by event, with upcoming and past events in separate tabs.
  * Each ticket displays as a styled stub showing: event name, date and venue, ticket tier, ticket ID, and a status badge (Confirmed, Cancelled, Checked In).
  * Each confirmed ticket includes its unique QR code that the attendee can tap to enlarge for scanning.
  * Ticket IDs can be copied to the clipboard with a single tap.
  * Cancelled tickets are shown greyed out with a strikethrough; the QR code and cancel button are hidden.
  * Checked-in tickets show a green "Checked In" badge and the check-in timestamp.
  * The page updates in place (without a full reload) when a ticket is cancelled.

---

### US-33: Booking Confirmation and Receipt

* **Priority:** 5 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to see a clear summary of my booking immediately after completing a purchase so that I can confirm the correct tickets were reserved and know the total I was charged.
* **Acceptance Criteria:**
  * After payment completes (or after a free booking confirms), the attendee lands on a "Booking confirmed" page.
  * The page shows booking ID, event title, date, venue, tier breakdown with quantities and unit prices, and grand total.
  * A "View my tickets" button links directly to My Tickets.
  * The same summary is accessible from My Tickets under the booking heading at any time.
  * Paid bookings show the Stripe payment reference for the attendee's records.

---

### US-34: Full Booking Cancellation — Cancel All Remaining Tickets in a Booking

* **Priority:** 13 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to cancel an entire booking at once so that I do not have to cancel each ticket individually when I cannot attend at all.
* **Acceptance Criteria:**
  * A "Cancel entire booking" option is available on the booking detail page when at least one active ticket remains and the event has not yet started.
  * Cancelling the entire booking cancels every active (non-checked-in) ticket in that booking in a single atomic operation.
  * Paid bookings issue one consolidated partial refund for the total value of all cancelled tickets via Stripe, using an idempotency key tied to the booking ID.
  * If the Stripe refund fails for any reason, no tickets are cancelled and the user sees a clear error message.
  * Released seats trigger the waitlist notifier for each affected tier.
  * Checked-in tickets within the booking are not cancelled; only active tickets are affected.
  * The booking status flips to `cancelled` once all active tickets are cancelled.

---

### US-35: Role-Based Navigation — Each Role Sees Its Own Pages

* **Priority:** 10 | **Points:** 2 | **Sprint:** 2 | **Role:** All Users | **Owner:** Yash Jugade
* **User Story:** As a user, I want the navigation and available pages to reflect my role so that I only see features relevant to me and cannot accidentally access pages I am not authorised for.
* **Acceptance Criteria:**
  * Attendees see: Browse Events, My Tickets, Account. Organizer and admin links are hidden.
  * Organizers see: Browse Events, My Events (dashboard), My Tickets, Account. Admin links are hidden.
  * Admins see: Browse Events, Admin panel (users, events, moderation queue), Account. Organizer links are hidden.
  * Super admin sees all three views via a role switcher in the nav.
  * Accessing a URL for a role the user does not have redirects to the appropriate "not found" or "unauthorised" page with an explanatory message.
  * Navigation changes are applied across all pages including mobile drawer nav.

---

### US-36: Admin Manages User Accounts — Suspend and Reactivate

* **Priority:** 12 | **Points:** 3 | **Sprint:** 2 | **Role:** Admin | **Owner:** Yash Jugade
* **User Story:** As an admin, I want to suspend user accounts that violate platform rules and reactivate them when appropriate so that I can maintain a safe community.
* **Acceptance Criteria:**
  * Admin can suspend any attendee or organizer account from the users table in the admin panel.
  * Suspension requires the admin to enter a brief reason, which is logged.
  * Suspended users cannot log in; they see a "Your account has been suspended" message with the reason.
  * Sessions belonging to a suspended user are invalidated immediately upon suspension.
  * Admin can reactivate a suspended account from the same panel; reactivation is also logged.
  * Admins cannot suspend other admin accounts.
  * Suspension and reactivation actions are covered by RSpec request specs.
