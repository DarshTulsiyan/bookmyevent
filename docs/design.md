# BookMyEvent — Design Document

BookMyEvent is a Ruby on Rails web application for publishing events and booking tickets.
There are three kinds of users:

- **Attendees** browse published events, book tickets and view their tickets.
- **Organizers** create events, define ticket tiers (e.g. General, VIP) and check attendees in at the door.
- **Admins** review events (approve / reject) and view all user accounts.

**Tech stack:** Ruby on Rails 8.1, PostgreSQL, server-rendered ERB views, `bcrypt` (`has_secure_password`) for authentication, RSpec + Cucumber for tests, GitHub Actions for CI (`.github/workflows/ci.yml`), and Render for CD.

---

## 1. System architecture

The app follows the standard Rails **Model–View–Controller** structure. Business rules live in the models and the database, controllers handle authorization and HTTP, and views are plain server-rendered templates.

```mermaid
flowchart LR
    Browser -->|HTTP request| Routes[config/routes.rb]
    Routes --> AppCtrl
    subgraph CTRL["Controllers"]
        AppCtrl["ApplicationController<br/>current_user + role checks"]
        Feature["Feature controllers<br/>Events, Bookings, Tickets,<br/>Admin, Sessions, Users, ..."]
        AppCtrl -. inherited by .-> Feature
    end
    Feature -->|render| Views[ERB views]
    Feature -->|"call model methods<br/>(e.g. Booking.place!, event.approve)"| Models
    Models -->|read / write| DB[(PostgreSQL)]
    Views -.->|HTML response| Browser
```

### Request flows

Every request follows the same path: **route → controller (`current_user`, plus a role check where the page needs one, from `ApplicationController`) → model → view**. The main flows:

| Flow | Request | Controller#action | Model work | Result |
|---|---|---|---|---|
| Home | `GET /` | `HomeController#index` | — | landing page |
| Sign up | `POST /signup` | `UsersController#create` | create `User` (attendee / organizer) | logged in, home page |
| Log in / out | `POST /login`, `DELETE /logout` | `SessionsController` | `User.authenticate_by` | session started / cleared |
| Browse events | `GET /events`, `GET /events/:id` | `EventsController#index`, `#show` | `Event.approved.upcoming`, `visible_to?` | events list / event page |
| Create / edit event | `POST /events`, `PATCH /events/:id` | `EventsController#create`, `#update` | create saves `Event` as `pending`; update keeps its status | event edit page |
| Manage ticket tiers | `POST /events/:id/tiers`, `PATCH/DELETE /events/:id/tiers/:tier_id` | `TicketTiersController` | save / delete `TicketTier` | event edit page |
| Approve / reject event | `PATCH /events/:id/approve`, `/reject` | `EventsController#approve`, `#reject` | `event.approve` / `event.reject` | pending events list |
| Book tickets | `POST /bookings` | `BookingsController#create` | `Booking.place!` | My Tickets (or event page with error) |
| View my tickets | `GET /my-tickets` | `TicketsController#index` | user's bookings with tickets | My Tickets page: compact ticket stubs with status and a **Show QR** button |
| Ticket QR image | `GET /my-tickets/:id/qr` | `TicketsController#qr` | current user's ticket on a confirmed booking (404 otherwise) | SVG QR code, `Cache-Control: no-store` |
| Check-in page | `GET /events/:event_id/check-in` | `CheckInsController#show` | attendance counts, event's tickets | scanner, search box, dashboard |
| Scan a QR code | `POST /events/:event_id/check-in/qr` | `CheckInsController#qr` | `Ticket.find_by_qr_credential` → `TicketCheckInService.call` | result panel (HTML fragment) |
| Live status | `GET /events/:event_id/check-in/status?since=` | `CheckInsController#status` | event totals, ids of tickets checked in since the cursor | JSON polled every 5 s by the check-in page |
| Find by Ticket ID / attendee | `GET /events/:event_id/check-in/search?q=` | `CheckInsController#search` | ticket by ID, or event bookings by purchaser name / email | ticket page, or matching attendees |
| View one ticket | `GET /events/:event_id/check-in/tickets/:ticket_id` | `CheckInsController#ticket` | ticket scoped to the event | ticket details with **CHECK IN** button |
| Manual check-in | `POST /events/:event_id/check-in/tickets/:ticket_id` | `CheckInsController#create` | `TicketCheckInService.call` | ticket or search page with result |
| My account | `GET /account` | `HomeController#account` | organizer's events | account page |
| Admin overview | `GET /admin`, `/admin/users`, `/admin/events/*` | `AdminController` | counts, users, events by status | admin pages |

### 1.1 Data model

```mermaid
erDiagram
    USER ||--o{ EVENT : "organizes"
    USER ||--o{ BOOKING : "makes"
    EVENT ||--o{ TICKET_TIER : "has"
    EVENT ||--o{ BOOKING : "receives"
    BOOKING ||--|{ TICKET : "has many"
    TICKET_TIER ||--o{ TICKET : "issues"
    USER |o--o{ TICKET : "checked in"

    USER {
        bigint id
        string name
        string email "unique, case-insensitive"
        string password_digest
        int role "attendee | organizer | admin"
        bool suspended
    }
    EVENT {
        bigint id
        bigint organizer_id
        string title
        text description
        string venue
        datetime starts_at
        int total_capacity
        int status "pending | approved | rejected"
    }
    TICKET_TIER {
        bigint id
        bigint event_id
        string name "unique per event"
        int capacity
        int tickets_sold
    }
    BOOKING {
        bigint id
        bigint user_id
        bigint event_id
    }
    TICKET {
        bigint id
        bigint booking_id
        bigint ticket_tier_id
        string qr_nonce "unique, random"
        string qr_token_digest "unique, SHA-256 of QR credential"
        datetime checked_in_at "NULL = not checked in"
        bigint checked_in_by_id "organizer who checked it in"
    }
```

### 1.2 Models (`app/models`)

| Model | Responsibility |
|---|---|
| `User` | Account and role (`attendee`, `organizer`, `admin`). Secure password, normalized unique email, `suspended` flag. Has organized events, bookings, and tickets through bookings. |
| `Event` | An event created by an organizer. Status lifecycle `pending → approved / rejected` (`approve`, `reject`). Visibility rule `visible_to?(user)`: approved events are public; others are visible only to their organizer and admins. Validates future start time, and that tier capacities fit in `total_capacity`. |
| `TicketTier` | A category of seats for an event (e.g. VIP). Tracks `capacity` and `tickets_sold`; exposes `seats_left` and `sold_out?`. Tier capacities may not exceed the event capacity, and capacity can't drop below tickets already sold. |
| `Booking` | One checkout by one attendee for one event. Belongs to a user and an event, and **has many tickets** — one per seat booked, possibly across several tiers (e.g. 2 General + 1 VIP = 3 tickets). `Booking.place!` is the single entry point for buying tickets. Its `id` is the user-facing **Booking ID**. |
| `Ticket` | One seat. Belongs to a booking and a tier; its `id` (shown as `ticket_code`, e.g. `#00042`) is the user-facing **Ticket ID**. Validates that its tier belongs to the booking's event. Gets its own QR credential when created (`qr_credential`, looked up with `find_by_qr_credential`). Records `checked_in_at` and `checked_in_by` when admitted. |
| `TicketQrCredential` | Creates and checks ticket QR credentials (see 3.9). Stores only a nonce and a digest per ticket. |

**Services (`app/services`):** `TicketCheckInService` is the only code that checks a ticket in. QR scans, Ticket ID check-ins and attendee-search check-ins all call it. It returns one of `checked_in`, `already_checked_in`, `invalid_ticket`, `wrong_event`, `not_valid` or `unauthorized`.

### 1.3 Controllers (`app/controllers`)

| Controller | Responsibility |
|---|---|
| `ApplicationController` | `current_user` from the session (suspended users are logged out); role filters `logged_in_only`, `attendee_only`, `organizer_only`, `admin_only`. |
| `UsersController` | Sign up. Role is checked against an allowlist (`attendee`, `organizer`) — admins can't self-register. |
| `SessionsController` | Log in / log out; login is rate-limited (10 attempts / 3 min). |
| `HomeController` | Landing page and **My account** (organizers see their events here). |
| `EventsController` | Public list of approved upcoming events and event pages; organizers create / edit their own events; admins `approve` / `reject`. |
| `TicketTiersController` | Organizers add / edit / delete tiers on their own events; a tier with sold tickets can't be deleted. |
| `BookingsController` | Turns the booking form into a call to `Booking.place!` and reports success or errors. |
| `TicketsController` | **My Tickets**: an attendee's bookings with their Ticket IDs, one QR code per ticket and each ticket's check-in status. |
| `CheckInsController` | **Event check-in** for the event's organizer only. Includes the attendance dashboard, QR scan endpoint, Ticket ID lookup, attendee search and manual check-in. Any other user gets 404. Check-in endpoints are rate limited. |
| `AdminController` | Dashboard with counts, user list, and pending / published / rejected event lists. |

### 1.4 Main interactions

- **Event lifecycle:** organizer creates event (`pending`) → adds tiers → admin approves (`approved`, now public and bookable) or rejects (`rejected`). Status can only change while `pending`, and the change happens under a row lock so two admins can't act on the same event at once.
- **Booking:** attendee opens an approved event → picks quantities per tier → `BookingsController#create` → `Booking.place!` creates one `Booking` and one `Ticket` per seat, and increments each tier's `tickets_sold` → redirect to My Tickets.
- **Check-in:** each ticket has its own QR code, so one buyer can hand a booking's tickets to different people. At the door, the organizer either scans the QR with a phone camera, or enters the Ticket ID / searches the purchaser and presses **CHECK IN**. All three paths go through `TicketCheckInService`. It checks in exactly one ticket, never the whole booking.

```mermaid
flowchart TD
    QR["Attendee's ticket QR"] --> Scanner["Phone scanner<br/>(html5-qrcode, rear camera)"]
    Scanner -->|"POST qr_token"| Find["Ticket.find_by_qr_credential<br/>(digest lookup)"]
    TID["Ticket ID"] --> Scoped["Ticket lookup scoped to this event"]
    Search["Purchaser name / email"] --> Scoped
    Find --> Svc
    Scoped -->|"organizer presses CHECK IN"| Svc["TicketCheckInService"]
    Svc --> Auth["Organizer owns event · ticket belongs to event ·<br/>booking confirmed · event approved"]
    Auth --> Upd["Conditional UPDATE<br/>WHERE checked_in_at IS NULL"]
    Upd --> DB[(PostgreSQL)]
```

---

## 2. User interface design

> The visual design has not been planned yet. The current UI is plain, unstyled HTML; this section records the page structure and workflows, and mock-ups will be added later.

### 2.1 Pages

| Page | URL | Who | Contents |
|---|---|---|---|
| Home | `/` | Everyone | Welcome, links to events / login / sign up |
| Sign up / Log in | `/signup`, `/login` | Guests | Forms; sign-up lets you pick Attendee or Organizer |
| Events | `/events` | Everyone | Approved, upcoming events |
| Event page | `/events/:id` | Depends on status | Details, tier table with seats left / "Sold Out", booking form (attendees) or status + approve / reject (admins) |
| New / edit event | `/events/new`, `/events/:id/edit` | Owning organizer | Event form and tier management |
| My account | `/account` | Logged in | Profile; organizers see their events and statuses |
| My Tickets | `/my-tickets` | Attendees | One ticket pass per booking, newest first: event, date, venue, tier summary (e.g. "2 × VIP · 2 × General"), ticket count, an "x / y checked in" bar and **Show QR codes**. Below it is a collapsible compact list of the booking's tickets (Ticket ID, type, status, Copy, **Show QR**). The list starts collapsed and opens when clicked, so even a 50-ticket booking stays one card. The QR viewer shows one large QR at a time, with previous / next (buttons, arrow keys or swipe). QR images load only when opened. |
| Event check-in | `/events/:id/check-in` | Owning organizer | Checked-in / remaining / total counts, **Scan QR** camera panel, Ticket ID or attendee search, ticket list |
| Check-in ticket | `/events/:id/check-in/tickets/:ticket_id` | Owning organizer | Ticket ID, event, ticket type, purchaser, status, and a **CHECK IN** button |
| Attendee search | `/events/:id/check-in/search?q=` | Owning organizer | Matching purchasers for this event only, their bookings (e.g. "2 / 4 checked in"), and a **Check In** button per ticket |
| Admin | `/admin`, `/admin/users`, `/admin/events/{pending,published,rejected}` | Admins | Summary counts, user list, event review lists |

The navigation bar changes by role: everyone sees **BookMyEvent** (home) and **Events**; guests also see **Sign up** and **Log in**; logged-in users see **My account** and **Log out**, plus **My Tickets** (attendees), **Create event** (organizers) or **Admin dashboard** (admins).

### 2.2 Key workflows

1. **Organizer publishes an event:** sign up as organizer → Create event → add ticket tiers → wait for approval (status shown on My account).
2. **Admin reviews:** Admin dashboard → Events awaiting approval → Approve or Reject (directly in the list, or from the event page).
3. **Attendee books:** Events → open event → choose quantities in one or more tiers → Book → My Tickets shows the Booking ID and one Ticket ID per seat. Sold-out tiers show "Sold Out" instead of a quantity box.
4. **Organizer checks attendees in:** My account, the event edit page, or the event page → **Check In Attendees** (approved events only).
   - **Scan QR:** tap Start scanning → point the phone at the attendee's QR → see the result → tap **Scan Next**.
   - **Enter / Search Ticket:** type a Ticket ID (e.g. `#00042`) or the purchaser's name or email → review the ticket → press **CHECK IN**.
   - **Results:** ✓ CHECKED IN (with the booking's "x / y tickets checked in" and the time), ⚠ ALREADY CHECKED IN (with the original time), ✕ INVALID TICKET, ✕ WRONG EVENT, or ✕ TICKET NOT VALID.

### 2.3 Mock-ups

_To be added._

---

## 3. Design decisions and trade-offs

### 3.1 Preventing overselling (race conditions)
Two attendees can try to buy the last seat at the same moment. `Booking.place!` runs in one database transaction and locks the selected tier rows (`SELECT … FOR UPDATE`), re-checks `seats_left` while holding the lock, then writes the tickets and updates `tickets_sold`. Tiers are always locked in `id` order so concurrent bookings can't deadlock. As a last line of defence, a database check constraint enforces `tickets_sold <= capacity`.
*Trade-off:* bookings for the same tier are processed one after another, which is fine at this scale and far simpler than a reservation/hold system.

### 3.2 All-or-nothing multi-tier bookings
If one tier in a request doesn't have enough seats, the whole booking is rolled back and no seats are taken from the other tiers. This keeps a booking consistent, at the cost of the user having to adjust and resubmit.

### 3.3 Booking vs. Ticket
A **Booking** groups one checkout; a **Ticket** is one seat. This gives each seat its own Ticket ID, QR code and check-in state while still showing purchases as a single order. A booking is never marked as checked in as a whole; attendance is counted per ticket. Tickets reach their user through the booking rather than storing `user_id` twice, so the two can't disagree.

### 3.4 Database IDs as Booking / Ticket IDs
We use the auto-increment primary keys (formatted, e.g. `#00042`) instead of generating random codes. They are guaranteed unique and need no extra column. *Trade-off:* they are sequential and guessable, so they must never be the only thing that grants access. My Tickets only ever loads the logged-in user's own bookings. Check-in by Ticket ID is limited to the event's organizer and to tickets of that event. Admission at the door uses a random QR credential, not these IDs (see 3.9).

### 3.5 Denormalized `tickets_sold` counter
Each tier stores `tickets_sold` instead of counting ticket rows every time. This makes "seats left" a cheap read and gives a single row to lock during booking. The counter is only changed inside `Booking.place!` and is protected by the check constraint.

### 3.6 Admin approval before publishing
New events start as `pending` and are hidden from attendees (404) until an admin approves them. Organizers can't set the status themselves (it is never taken from the form). This adds a review step but stops unreviewed events from being sold.

### 3.7 Admin accounts
Admin accounts can't be created through sign-up (only attendee and organizer can be chosen). For now, the admin account is created from `db/seeds.rb` (`bin/rails db:seed`).

### 3.8 Server-rendered HTML
Pages are rendered by Rails (ERB + Turbo) rather than a separate JavaScript front end. This keeps one codebase and makes behaviour easy to test with request specs and Cucumber, at the cost of a less dynamic UI for now.

### 3.9 Static, opaque QR credentials per ticket
Every ticket gets its own QR code. The QR never contains a ticket, booking, event or user ID, an email, or a URL with an ID in it. It contains `BME1-` followed by an HMAC-SHA256 of a random 144-bit per-ticket nonce, keyed from `secret_key_base`. The database stores only the nonce and the SHA-256 digest of the credential (both unique). A scan is looked up by digest, and anything that isn't in the `BME1-` format is rejected without a database query. QR values are filtered from logs (`filter_parameters` includes `:qr_`).
*Trade-offs:*
- The QR is static, so it never changes and works offline as a screenshot, but anyone holding it can use it. Single use limits the damage: the first scan wins.
- A database leak alone isn't enough to forge QR codes, because the server key is also needed.
- Rotating `SECRET_KEY_BASE` changes every ticket's QR code.
- Tickets that existed before this feature were given credentials by the migration.

### 3.10 Atomic, single-use check-in
Two devices can scan the same QR at the same moment. `TicketCheckInService` does the check-in as one conditional `UPDATE`:
- It only updates the ticket if `checked_in_at IS NULL`, the booking is confirmed, and the event is approved and owned by this organizer.
- PostgreSQL makes the second request wait for the first. When it re-checks the `WHERE` clause it matches no rows, so it reports **already checked in** with the original time.

This avoids holding explicit locks and re-checks authorization at the moment of the write. A concurrency spec runs 2 and 5 threads against one ticket and expects exactly one success.

Supporting database constraints:
- Unique QR digests.
- `checked_in_by_id` can only be set when `checked_in_at` is set.
- `checked_in_by_id` is a foreign key to `users` and becomes NULL if that user is deleted.

### 3.11 Check-in authorization and data exposure
Every check-in endpoint requires an organizer who owns the event; anyone else gets 404, as with event editing. Rails CSRF protection covers the scanner's POSTs, and the scanner sends the CSRF token.

Tickets are always looked up within the current event, so:
- An organizer can't open or check in another event's ticket by changing the URL. The Ticket ID page returns 404.
- A QR code from another event shows **WRONG EVENT** without any of that ticket's details.

Attendee search only returns confirmed bookings for this event, so a purchaser's tickets for other events never appear. `LIKE` wildcards in the search text are escaped. The server ignores any `ticket_id`, `event_id`, `user_id` or check-in state sent by the client.

### 3.12 Browser-based scanner
Organizers scan from the website on their phone instead of a native app. The `checkin-scanner` Stimulus controller loads `html5-qrcode`, which is saved in `vendor/javascript`, pinned with `preload: false`, and only loaded on the check-in page. It asks for the rear camera only (`facingMode: "environment"`), with no microphone. Browsers only allow camera access over HTTPS (or `localhost`); the page says so and points to Ticket ID search when the camera isn't available.

How the scanner behaves:
- It sends one request at a time.
- The camera starts by itself when the page opens (the browser asks for permission the first time). The **Start scanning** button only appears if it cannot start.
- After each result, scanning resumes by itself after about 2.5 seconds and the result stays visible until the next scan. **Scan Next** resumes immediately.
- It ignores the same QR for 10 seconds, so a ticket still held up to the camera is not reported as "already checked in".
- It releases the camera when the tab is hidden or the page is left, and restarts it on return.
- Every 5 seconds the page asks the server for the current totals and any tickets checked in since its last check, on any device. It updates the counts and those tickets' rows, so several organizers scanning on different phones all see the same list. Polling pauses while the tab is hidden and stops if the organizer is logged out.

Ticket ID search and attendee search work as a fallback when there's no camera.
