# BookMyEvent User Stories

## Project Overview

* **App Name:** BookMyEvent
* **Team:** Team Earth (Darsh Tulsiyan, Varsha Goalla, Ankita Dan, Tanvi Patel, Bhagavatiraj Yadav, Yash Jugade)
* **Tech Stack:** Ruby on Rails, PostgreSQL

## Product Goal and ordering

Enable organizers to publish reviewed events and attendees to discover events, book within capacity, pay safely in a sandbox, and manage tickets through cancellation or check-in.

The [product backlog](backlog.md) defines the current delivery order. Priority values below are historical story metadata; they are not a unique current ordering. The final scope is 20 stories and 60 points across two sprints. Estimates are relative effort, not hours. Implemented work must also pass the [Definition of Done](planning.md#definition-of-done) before it is counted as an accepted Increment.

## User Stories

### US-01: User Sign Up, Log In, and Log Out

* **Priority:** 1 | **Points:** 5 | **Sprint:** 1 | **Role:** All Users | **Owner:** Darsh Tulsiyan
* **User Story:** As a user, I want to create an account, log in, and log out securely so that I can access features specific to my role.
* **Issue:** [#17](https://github.com/DarshTulsiyan/bookmyevent/issues/17)
* **Acceptance Criteria:**
  * System allows sign up with valid details and role selection (Attendee or Organizer); admin access follows the reviewed request process.
  * System allows login with valid credentials.
  * System grants access to role-appropriate features.
  * System allows secure log out to end session.

### US-02: Organizer Creates an Event

* **Priority:** 2 | **Points:** 5 | **Sprint:** 1 | **Role:** Organizer | **Owner:** Tanvi Patel
* **User Story:** As an organizer, I want to create an event with title, description, venue, date, and capacity so that it can be submitted for approval.
* **Issue:** [#20](https://github.com/DarshTulsiyan/bookmyevent/issues/20)
* **Acceptance Criteria:**
  * Organizer enters title, description, venue, date, and total capacity.
  * System assigns a unique Event ID.
  * System creates the event as a draft. Submitting valid venue proof moves it to pending approval (US-12).

### US-03: Organizer Defines Ticket Tiers with Capacity

* **Priority:** 3 | **Points:** 5 | **Sprint:** 1 | **Role:** Organizer | **Owner:** Ankita Dan
* **User Story:** As an organizer, I want to define ticket tiers with separate capacities so that I can offer options without exceeding overall event capacity.
* **Issue:** [#26](https://github.com/DarshTulsiyan/bookmyevent/issues/26)
* **Acceptance Criteria:**
  * Organizer sets tier names and individual capacities (e.g., General Admission, VIP).
  * System assigns a unique ID to each tier.
  * System ensures total tier capacities do not exceed total event capacity.

### US-04: Attendee Browses Public Events

* **Priority:** 4 | **Points:** 2 | **Sprint:** 1 | **Role:** Attendee / Visitor | **Owner:** Yash Jugade
* **User Story:** As an attendee, I want to browse approved public events so that I can view event details and available spots.
* **Issue:** [#24](https://github.com/DarshTulsiyan/bookmyevent/issues/24)
* **Acceptance Criteria:**
  * System displays approved public events with title, date, venue, and available spots.
  * User can click an event to view full details.
  * Pending and rejected events are hidden from the public.

### US-05: Attendee Books Tickets and Receives a Booking ID with Ticket IDs

* **Priority:** 5 | **Points:** 5 | **Sprint:** 1 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to book one or more tickets across the tiers of an event in a single booking so that I receive one Booking ID with a unique numeric Ticket ID for every seat.
* **Issue:** [#25](https://github.com/DarshTulsiyan/bookmyevent/issues/25)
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
* **Issue:** [#48](https://github.com/DarshTulsiyan/bookmyevent/issues/48)
* **Acceptance Criteria:**
  * Each ticket gets a unique, securely generated QR token and its own QR code, which attendees can view from their ticket details.
  * Organizers can scan QR codes on event day. The system checks that the ticket exists and belongs to the correct event, then marks it checked in with a timestamp.
  * Duplicate check-ins are blocked. Invalid codes and tickets that are already checked in each show a clear message.
  * Only authorized organizers can check in tickets for their own events.

### US-07: Admin Approves or Rejects Events

* **Priority:** 7 | **Points:** 3 | **Sprint:** 1 | **Role:** Admin | **Owner:** Bhagavatiraj Yadav
* **User Story:** As an admin, I want to approve or reject submitted events so that only valid events are published.
* **Issue:** [#18](https://github.com/DarshTulsiyan/bookmyevent/issues/18)
* **Acceptance Criteria:**
  * Admin reviews pending events and sets status to approved or rejected.
  * Approved events become visible on public listing.
  * Rejected events remain hidden.

### US-08: Sold-Out Message When Capacity Is Full

* **Priority:** 6 | **Points:** 2 | **Sprint:** 1 | **Role:** Attendee | **Owner:** Bhagavatiraj Yadav
* **User Story:** As an attendee, I want to see a clear "Sold Out" message when an event or tier is full so that I cannot register for full events.
* **Issue:** [#19](https://github.com/DarshTulsiyan/bookmyevent/issues/19)
* **Acceptance Criteria:**
  * System blocks registration when capacity reaches 0.
  * System displays clear "Sold Out" error message.
  * No ticket or registration record is created.


### US-09: Organizer Dashboard

* *Priority:* 11 | *Points:* 3 | *Sprint:* 2 | *Role:* Organizer | *Owner:* Ankita Dan
* *User Story:* As an organizer, I want a sales dashboard for my events so that I can track ticket sales, revenue, and seat availability.
* *Issue:* [#66](https://github.com/DarshTulsiyan/bookmyevent/issues/66)
* *Acceptance Criteria:*
  * Dashboard displays total confirmed revenue and tickets sold.
  * Pending bookings are displayed separately as reserved seats and are not counted as confirmed sales.
  * Dashboard displays ticket sales, revenue, and reserved seats breakdowns for each ticket tier.
  * Revenue is calculated using the prices captured in booking items.
  * Available seats are displayed for each ticket tier.
  * Only organizers can access the dashboard.
  * Organizers can view sales data only for their own events.
  * RSpec tests cover dashboard access, role-based authorization, confirmed revenue and ticket sales, pending reservations, tier-wise breakdowns, captured booking prices, seat availability, and organizer data isolation.


### US-10: Admin Dashboard

* **Priority:** 12 | **Points:** 3 | **Sprint:** 1 | **Role:** Admin | **Owner:** Yash Jugade
* **User Story:** As an admin, I want a dashboard showing system statistics and moderation queues so that I can manage the platform.
* **Issue:** [#23](https://github.com/DarshTulsiyan/bookmyevent/issues/23)
* **Acceptance Criteria:**
  * Dashboard displays total users, total events, and total registrations.
  * Admin can approve/reject events and manage user accounts.
  * Non-admins cannot access this page.


### US-11: Waitlist for Sold-Out Tiers

* **Priority:** 14 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to join a waitlist for a sold-out ticket tier so that I can get a ticket automatically if one becomes available.
* **Issue:** [#69](https://github.com/DarshTulsiyan/bookmyevent/issues/69)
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


### US-12: Organizer Uploads Venue Booking Proof for Admin Review

* **Priority:** 15 | **Points:** 2 | **Sprint:** 2 | **Role:** Organizer / Admin | **Owner:** Darsh Tulsiyan
* **User Story:** As an organizer, I want to upload proof that I have booked the venue (a PDF or image of the booking confirmation) when I submit an event so that the admin can verify it before approving the event.
* **Issue:** [#36](https://github.com/DarshTulsiyan/bookmyevent/issues/36)
* **Acceptance Criteria:**
  * Organizer can attach a venue booking proof file when creating or editing an event.
  * System accepts only PDF, JPG, and PNG files and rejects other file types and files that are too large, with an error message.
  * An event cannot be approved until a venue booking proof is attached.
  * Admin can view or download the attached proof while reviewing the pending event, then approve or reject it.
  * Only the event's organizer and admins can access the proof file.


### US-13: Attendee Cancels a Confirmed Ticket

* **Priority:** 13 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Varsha Goalla
* **User Story:** As an attendee, I want to cancel an individual confirmed ticket before the event starts so that I can release my seat and receive a refund if I paid for it.
* **Issue:** [#68](https://github.com/DarshTulsiyan/bookmyevent/issues/68)
* **Acceptance Criteria:**
  * A Cancel button appears on each individual ticket in My Tickets when the event is in the future, the ticket has not been checked in, and the booking is confirmed.
  * Paid tickets trigger a partial Stripe refund before any seat is released. If the refund fails, the cancellation is aborted and the seat is not lost.
  * Free tickets cancel immediately with no payment processing.
  * Cancelling a ticket decreases tickets sold and increases available seats for that tier.
  * Cancelled tickets show a "Cancelled" badge in the wallet; the QR code and cancel button are hidden.
  * If the last active ticket in a booking is cancelled, the booking is automatically cancelled too.
  * Tickets that have been checked in cannot be cancelled.
  * Tickets for events that have already started cannot be cancelled.
  * The seat count on the event page updates live for all viewers without a page reload when a ticket is cancelled.


### US-14: Organizer Configures Ticket Tier Prices

* **Priority:** 3 | **Points:** 2 | **Sprint:** 2 | **Role:** Organizer | **Owner:** Bhagavatiraj Yadav
* **Issue:** [#47](https://github.com/DarshTulsiyan/bookmyevent/issues/47)
* **User Story:** As an organizer, I want to set a price for each ticket tier so that attendees can see the cost and pay the correct amount before booking.
* **Acceptance Criteria:**
  * Only the owning organizer can set or change tier prices.
  * Prices accept zero or positive amounts with at most two decimal places.
  * Invalid prices display validation errors.
  * Event details display each tier’s price and currency.
  * Existing tiers default to free.
  * Pending or approved events lock tier changes. An eligible event must be withdrawn to draft, edited, and resubmitted for admin review; events with bookings cannot be withdrawn.

---

### US-15: Stripe Sandbox Payment for Ticket Bookings

* **Priority:** 5 | **Points:** 3 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Bhagavatiraj Yadav
* **Issue:** [#60](https://github.com/DarshTulsiyan/bookmyevent/issues/60)
* **User Story:** As an attendee, I want to pay for my selected tickets through Stripe Sandbox so that I can complete a realistic checkout and receive my tickets only after successful payment.
* **Acceptance Criteria:**
  * Paid bookings reserve seats and redirect to Stripe Sandbox with the correct ticket quantities and total. Free bookings confirm immediately.
  * Verified payment webhooks confirm bookings and issue tickets exactly once. Expired checkouts release reserved seats.
  * Attendees can view and retry only their own checkouts, with clear payment status and error messages.
  * The flow works locally and on Render, with secrets stored in environment variables and automated tests covering checkout and webhook handling.

---

### US-16: UI Design System and Responsive Layout

* **Priority:** 2 | **Points:** 2 | **Sprint:** 2 | **Role:** All Users | **Owner:** Tanvi Patel
* **Issue:** [#39](https://github.com/DarshTulsiyan/bookmyevent/issues/39)
* **User Story:** As a user, I want a polished, responsive interface with consistent light and dark themes so that I can use BookMyEvent comfortably on any device.
* **Acceptance Criteria:**
  * The new design system supports light and dark themes, a responsive layout, mobile navigation, toast notifications and a styled confirm dialog. Account, My Tickets (ticket stubs with copy) and the auth pages are restyled to match.
  * The events pages have hero stats, live search and sort, a grid/list toggle, availability meters, a live countdown, and a ticket stepper with an order summary.
  * Organizers get a live event preview, publishing progress steps, capacity allocation, and ticket tiers that can be added, updated or deleted without a page reload (Turbo Streams, with the plain HTML fallback kept). Date and time fields use a themed flatpickr picker with quick presets.
  * Admins get dashboard stats and charts, a filterable users table, and a compact review queue with search, document filters, sorting and an inline reject reason. Authorization documents (verified PDF, JPG or PNG) can be previewed in a modal through ?view=1, and downloads work as before.

---

### US-17: Attendee Cancels a Pending Checkout

* **Priority:** 6 | **Points:** 2 | **Sprint:** 2 | **Role:** Attendee | **Owner:** Ankita Dan
* **Issue:** [#64](https://github.com/DarshTulsiyan/bookmyevent/issues/64)
* **User Story:** As an attendee, I want to cancel a pending checkout to abandon my reservation and immediately release the reserved seats to other users.
* **Acceptance Criteria:**
  * A "Cancel checkout" button appears on the pending booking page and My Tickets for any booking in `pending_payment` status.
  * Clicking cancel expires the associated Stripe Checkout Session before marking the booking as cancelled.
  * Reserved seats are released immediately after successful cancellation so other attendees (or waitlisted users) can claim them.
  * If the Stripe session expiration fails, the booking remains in `pending_payment` and the seats are not released; an error message is shown.
  * Confirmed or completed bookings cannot be cancelled through this flow (they go through the per-ticket cancellation flow, US-13).
  * Only the booking owner can cancel their own pending checkout.
  * Cancellation is covered by RSpec service specs and Cucumber scenarios.


---

### US-18: Recommender System — Similar Events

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


### US-19: Admin Access Request and Promotion

* **Backlog origin:** Added to Sprint 2 following professor stakeholder feedback.
- **Priority:** 12 | **Points:** 2 | **Sprint:** 2 | **Role:** Admin | **Owner:** Yash Jugade
- **Issue:** [#73](https://github.com/DarshTulsiyan/bookmyevent/issues/73)
- **User Story:** As a user who needs admin access, I want to submit an access request so that a designated administrator can review and approve it.
- **Acceptance Criteria:**
  - A visitor can submit an admin access request with their name, email, reason, and password.
  - The requested email must not already belong to an account with another role.
  - The system validates required fields, email format, and duplicate or invalid requests.
  - Only the designated administrator can view, approve, or reject access requests.
  - When approved, the requester receives an admin account using the submitted email and password.
  - When rejected, the requester does not receive admin access, and the reviewer can record a reason.
  - RSpec and Cucumber tests cover request validation, authorization, approval, and rejection workflows.

---

### US-20: Sudo Role with Access to All Workspaces

* **Backlog origin:** Added to Sprint 2 following professor stakeholder feedback.
* **Priority:** 10 | **Points:** 3 | **Sprint:** 2 | **Role:** Admin | **Owner:** Yash Jugade
* **Issue:** [#74](https://github.com/DarshTulsiyan/bookmyevent/issues/74)
* **User Story:** As a developer, I want a sudo account that can open the Admin, Attendee, and Organizer workspaces from one login so that I can test and support all parts of the platform without maintaining separate accounts.
* **Acceptance Criteria:**
  * A sudo user role exists and can be seeded locally using `SUDO_EMAIL` and `SUDO_PASSWORD` environment variables.
  * Sudo users see workspace navigation links for all three roles (Admin, Attendee, Organizer).
  * Sudo users pass all relevant workspace access guards.
  * Organizer event management remains scoped to events owned by the sudo account — sudo does not grant access to other organizers' events.
  * Regular admins, organizers, and attendees cannot access sudo workspace links.
  * RSpec and Cucumber tests cover workspace access and authorization for the sudo role.
