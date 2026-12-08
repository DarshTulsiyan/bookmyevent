# BookMyEvent — Design Document

BookMyEvent is a Ruby on Rails web application for publishing events and booking tickets.
There are three kinds of users:

- **Attendees** browse published events, book tickets and view their tickets.
- **Organizers** create events, define ticket tiers (e.g. General, VIP) and check attendees in at the door.
- **Admins** review events (approve / reject) and view all user accounts.

**Tech stack:** Ruby on Rails 8.1, PostgreSQL, server-rendered ERB views with Hotwire (Turbo Drive, Turbo Streams, Stimulus), `bcrypt` (`has_secure_password`) for authentication, Stripe Sandbox for payments, ActionCable + Solid Cable for real-time WebSocket broadcasts, RSpec + Cucumber for tests, SimpleCov for coverage, GitHub Actions for CI (`.github/workflows/ci.yml`), and Render for CD.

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

Every request follows the same path: **route → controller (current_user + role check) → model/service → view**.

#### Authentication

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Sign up | `GET /signup` | `UsersController#new` | — | Sign-up form |
| Sign up | `POST /signup` | `UsersController#create` | `User.create!` role: attendee or organizer | Logged in, redirect to home |
| Log in | `GET /login` | `SessionsController#new` | — | Login form |
| Log in | `POST /login` | `SessionsController#create` | `User.authenticate_by` | Session set, redirect home |
| Log out | `DELETE /logout` | `SessionsController#destroy` | Session cleared | Redirect to home |
| Request admin access | `GET /admin-access-requests/new` | `AdminAccessRequestsController#new` | — | Request form |
| Submit admin access request | `POST /admin-access-requests` | `AdminAccessRequestsController#create` | `AdminAccessRequest.create!` status: pending | Confirmation page |
| Approve access request | `PATCH /admin/access-requests/:id/approve` | `Admin::AccessRequestsController#approve` | Update status approved, create `User` with role admin | Admin access requests list |
| Reject access request | `PATCH /admin/access-requests/:id/reject` | `Admin::AccessRequestsController#reject` | Update status rejected, store reviewer note | Admin access requests list |

#### Events (public)

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Browse events | `GET /` or `GET /events` | `EventsController#index` | `Event.approved.upcoming` | Events listing with search, sort, grid/list toggle |
| View event | `GET /events/:id` | `EventsController#show` | Load event + tiers + waitlist state | Event page with booking form or sold-out/waitlist controls |

#### Events (organizer)

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| New event form | `GET /events/new` | `EventsController#new` | — | Event creation form |
| Create event | `POST /events` | `EventsController#create` | `Event.create!` status: draft | Event edit page |
| Edit event form | `GET /events/:id/edit` | `EventsController#edit` | Load event (organizer only) | Event edit form + tier management |
| Update event | `PATCH /events/:id` | `EventsController#update` | `event.update!` | Event edit page |
| Submit for review | `PATCH /events/:id/submit_for_review` | `EventsController#submit_for_review` | Upload authorization doc, set status: pending | Event edit page |
| Withdraw for editing | `PATCH /events/:id/withdraw_for_editing` | `EventsController#withdraw_for_editing` | Set status: draft, clear rejection reason | Event edit page |
| View authorization document | `GET /events/:id/authorization_document` | `EventsController#authorization_document` | Active Storage redirect — organizer + admin only | Inline PDF/image or download |

#### Ticket Tiers (organizer)

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Add tier | `POST /events/:id/tiers` | `TicketTiersController#create` | `TicketTier.create!` capacity, price | Tier row via Turbo Stream |
| Update tier | `PATCH /events/:id/tiers/:tier_id` | `TicketTiersController#update` | `tier.update!` | Updated tier row via Turbo Stream |
| Delete tier | `DELETE /events/:id/tiers/:tier_id` | `TicketTiersController#destroy` | `tier.destroy!` (blocked if tickets sold) | Remove tier row via Turbo Stream |

#### Events (admin)

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Approve event | `PATCH /events/:id/approve` | `EventsController#approve` | `event.approve` → status: approved | Pending events list |
| Reject event | `PATCH /events/:id/reject` | `EventsController#reject` | `event.reject(reason)` → status: rejected | Pending events list |

#### Bookings

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Book tickets (free) | `POST /bookings` | `BookingsController#create` | `Booking.reserve!` → confirmed booking + tickets + `tickets_sold++` | Redirect to My Tickets |
| Book tickets (paid) | `POST /bookings` | `BookingsController#create` | `Booking.reserve!` → pending_payment booking + booking_items; seats held via `reserved_quantity` | Redirect to Stripe Checkout |
| View booking | `GET /bookings/:id` | `BookingsController#show` | Load booking + items (owner only) | Booking confirmation/receipt page |
| Go to Stripe checkout | `POST /bookings/:id/checkout` | `BookingsController#checkout` | `StripeCheckout` — retrieve or create Checkout Session | Redirect to Stripe |
| Cancel pending checkout | `DELETE /bookings/:id/cancel` | `BookingsController#cancel` | `StripeCheckoutCancellation` — expire Stripe session, cancel booking, release seats, re-trigger waitlist | Redirect to booking page |
| Stripe webhook | `POST /stripe/webhook` | `StripeWebhooksController#create` | `StripeWebhookHandler` — idempotency check via `StripeWebhookEvent`; on `checkout.session.completed`: `booking.apply_stripe_session!` → create tickets + `tickets_sold++` + confirm; on `checkout.session.expired`: set expired + release seat + re-trigger waitlist | 200 OK |

#### Tickets

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Book single-tier ticket (shortcut) | `POST /tickets` | `TicketsController#create` | `Booking.reserve!` (single tier) | Redirect to Stripe or My Tickets |
| Cancel confirmed ticket | `DELETE /tickets/:id/cancel` | `TicketsController#cancel` | `TicketCanceller` — Stripe partial refund (paid only), `ticket.cancelled_at`, `tickets_sold--`, booking cancelled if last ticket, `WaitlistNotifier.call` | Redirect to My Tickets |
| View My Tickets | `GET /my-tickets` | `TicketsController#index` | Load confirmed + pending + cancelled bookings for current user | My Tickets wallet with All/Upcoming/Past/Cancelled tabs |
| Ticket QR image | `GET /my-tickets/:id/qr` | `TicketsController#qr` | Load ticket (confirmed booking, current user only), `Cache-Control: no-store` | SVG QR code |

#### Waitlist

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Join waitlist | `POST /waitlist_entries` | `WaitlistEntriesController#create` | `WaitlistEntry.create!` status: waiting | Redirect to event page |
| Leave waitlist | `DELETE /waitlist_entries/:id` | `WaitlistEntriesController#destroy` | `entry.update!(status: :abandoned)` | Redirect to event page |

#### Check-in (organizer)

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Check-in dashboard | `GET /events/:id/check-in` | `CheckInsController#show` | Load attendance counts + ticket list (organizer only) | Scanner + search dashboard |
| Scan QR code | `POST /events/:id/check-in/qr` | `CheckInsController#qr` | `Ticket.find_by_qr_credential` → `TicketCheckInService.call` | Result panel (Turbo Stream) |
| Live status poll | `GET /events/:id/check-in/status?since=` | `CheckInsController#status` | Event totals + tickets checked in since cursor | JSON (polled every 5 s) |
| Search by Ticket ID / attendee | `GET /events/:id/check-in/search?q=` | `CheckInsController#search` | Ticket by ID or confirmed bookings by purchaser name/email (this event only) | Ticket detail page or attendee list |
| View ticket for check-in | `GET /events/:id/check-in/tickets/:ticket_id` | `CheckInsController#ticket` | Load ticket scoped to this event (organizer only) | Ticket details + CHECK IN button |
| Manual check-in | `POST /events/:id/check-in/tickets/:ticket_id` | `CheckInsController#create` | `TicketCheckInService.call` | Ticket page or search page with result |

#### Organizer dashboard

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Organizer dashboard | `GET /organizer` | `OrganizerController#dashboard` | Organizer's events with attendance counts | Dashboard listing |

#### Admin

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| Admin overview | `GET /admin` | `AdminController#dashboard` | Totals by event status and user role | Stats dashboard |
| Users list | `GET /admin/users` | `AdminController#users` | All users with role and status | Users table |
| Pending events | `GET /admin/events/pending` | `AdminController#pending_events` | Events with status: pending | Pending review list |
| Published events | `GET /admin/events/published` | `AdminController#published_events` | Events with status: approved | Published list |
| Rejected events | `GET /admin/events/rejected` | `AdminController#rejected_events` | Events with status: rejected | Rejected list |
| Access requests list | `GET /admin/access-requests` | `Admin::AccessRequestsController#index` | All admin access requests | Requests list |
| View access request | `GET /admin/access-requests/:id` | `Admin::AccessRequestsController#show` | Single access request | Request detail page |

#### Account

| Flow | Method + Path | Controller#action | Model work | Result |
|---|---|---|---|---|
| My account | `GET /account` | `HomeController#account` | Current user; organizer's events | Account page |

#### System

| Flow | Method + Path | Controller#action | Result |
|---|---|---|---|
| Health check | `GET /up` | `Rails::HealthController#show` | 200 if app boots, 500 otherwise |
| ActionCable WebSocket | `GET /cable` (upgraded to WS) | ActionCable | Real-time seat/ticket/toast broadcasts |

---

### 1.1 Data model

```mermaid
erDiagram
    USER ||--o{ EVENT : "organizes"
    USER ||--o{ BOOKING : "makes"
    USER ||--o{ WAITLIST_ENTRY : "joins"
    USER ||--o{ ADMIN_ACCESS_REQUEST : "reviewed by"
    EVENT ||--o{ TICKET_TIER : "has"
    EVENT ||--o{ BOOKING : "receives"
    EVENT ||--o{ WAITLIST_ENTRY : "has"
    BOOKING ||--|{ BOOKING_ITEM : "has"
    BOOKING ||--|{ TICKET : "has"
    BOOKING ||--o| WAITLIST_ENTRY : "originated from"
    TICKET_TIER ||--o{ BOOKING_ITEM : "referenced by"
    TICKET_TIER ||--o{ TICKET : "issues"
    TICKET_TIER ||--o{ WAITLIST_ENTRY : "queued for"
    USER |o--o{ TICKET : "checks in"

    USER {
        bigint id PK
        string name
        string email "unique, case-insensitive"
        string password_digest
        int role "0 attendee 1 organizer 2 admin 3 sudo"
        boolean suspended
        boolean admin_access_request_reviewer
    }

    ADMIN_ACCESS_REQUEST {
        bigint id PK
        bigint reviewed_by_id FK
        string name
        string email
        text reason
        string password_digest
        int status "0 pending 1 approved 2 rejected"
        text reviewer_note
        datetime reviewed_at
    }

    EVENT {
        bigint id PK
        bigint organizer_id FK
        string title
        text description
        string venue
        datetime starts_at
        int total_capacity
        int status "0 pending 1 approved 2 rejected 3 draft"
        text rejection_reason
        string authorization_document "Active Storage attachment"
    }

    TICKET_TIER {
        bigint id PK
        bigint event_id FK
        string name "unique per event"
        int capacity
        int tickets_sold "default 0"
        int price_cents "default 0, 0 means free"
    }

    BOOKING {
        bigint id PK
        bigint user_id FK
        bigint event_id FK
        string status "pending_payment confirmed cancelled expired"
        bigint total_cents
        string currency "default usd"
        datetime expires_at "required when pending_payment"
        datetime confirmed_at
        string stripe_checkout_session_id "unique, nullable"
        string stripe_payment_intent_id "unique, nullable"
        datetime cancelled_at
    }

    BOOKING_ITEM {
        bigint id PK
        bigint booking_id FK
        bigint ticket_tier_id FK
        string tier_name "snapshot at booking time"
        int quantity
        int unit_price_cents "snapshot at booking time"
    }

    TICKET {
        bigint id PK
        bigint booking_id FK
        bigint ticket_tier_id FK
        bigint checked_in_by_id FK
        string qr_nonce "unique 144-bit random"
        string qr_token_digest "unique SHA-256 hex"
        datetime checked_in_at
        datetime cancelled_at
    }

    WAITLIST_ENTRY {
        bigint id PK
        bigint user_id FK
        bigint event_id FK
        bigint ticket_tier_id FK
        bigint booking_id FK "nullable"
        int status "0 waiting 1 notified 2 converted 3 abandoned"
    }

    STRIPE_WEBHOOK_EVENT {
        bigint id PK
        string stripe_event_id "unique, idempotency guard"
        string event_type
        datetime processed_at
    }
```

**Key computed value — `seats_left` (not stored):**
```
seats_left = capacity - tickets_sold - reserved_quantity
reserved_quantity = SUM(booking_items.quantity)
                    WHERE booking.status = 'pending_payment'
                    AND   booking.expires_at > NOW()
```

**Database check constraints:**
- `admin_access_requests.status IN (0,1,2)`
- `users.role IN (0,1,2,3)`
- `events.status IN (0,1,2,3)` and `total_capacity > 0`
- `ticket_tiers.capacity > 0`, `price_cents >= 0`, `0 <= tickets_sold <= capacity`
- `bookings.status IN ('pending_payment','confirmed','cancelled','expired')`, `total_cents >= 0`, pending_payment requires `expires_at NOT NULL`
- `booking_items.quantity > 0`, `unit_price_cents >= 0`
- `tickets.qr_token_digest` length = 64, `checked_in_by_id IS NULL OR checked_in_at IS NOT NULL`
- `waitlist_entries.status IN (0,1,2,3)`

---

---

## 1a. Payment flow (Stripe Sandbox)

```mermaid
sequenceDiagram
    participant A as Attendee
    participant App as Rails App
    participant Stripe

    A->>App: POST /bookings (paid tier)
    App->>App: Booking.reserve! — creates pending_payment booking + booking_items
    App->>Stripe: StripeCheckout — create Checkout Session (expires_at = 35 min)
    App->>A: Redirect to Stripe Checkout
    A->>Stripe: Enters card details and pays
    Stripe->>App: POST /stripe/webhooks (checkout.session.completed)
    App->>App: StripeWebhookHandler — idempotency check
    App->>App: booking.apply_stripe_session! — create tickets, increment tickets_sold, confirm booking
    App->>A: My Tickets shows confirmed booking

    A->>Stripe: Clicks Back / Cancel without paying
    Stripe->>App: POST /stripe/webhooks (checkout.session.expired)
    App->>App: booking.apply_stripe_session! — set status expired
    App->>App: handle_waitlist_on_status_change — release seat, re-promote waitlist
```

---

## 1b. Per-ticket cancellation flow

```mermaid
flowchart TD
    A[Attendee clicks Cancel ticket] --> B{ticket.cancellable?}
    B -- No --> C[Show error message]
    B -- Yes --> D[TicketCanceller.call]
    D --> E[Lock: ticket → booking → tier]
    E --> F{Paid ticket?}
    F -- Yes --> G[Stripe refund via idempotency key]
    G -- Fails --> H[Raise RefundFailed — no DB changes]
    F -- No --> I[ticket.update! cancelled_at]
    G -- OK --> I
    I --> J[tier.tickets_sold -= 1]
    J --> K[booking_item.quantity -= 1 or destroy]
    K --> L{Last active ticket?}
    L -- Yes --> M[booking cancelled]
    L -- No --> N[Booking stays confirmed]
    M --> O[WaitlistNotifier.call tier]
    N --> O
    O --> P[Promote next waiting attendee]
```

---

## 1c. Waitlist flow

```mermaid
flowchart TD
    Join[Attendee joins waitlist] --> WE[WaitlistEntry created status=waiting]
    Cancel[Ticket cancelled or checkout expired] --> WN[WaitlistNotifier.call tier]
    WN --> Next[Find first waiting entry FIFO by created_at]
    Next --> Free{Free tier?}
    Free -- Yes --> FC[Booking.create! confirmed + Ticket + tickets_sold++]
    FC --> Conv[entry.status = converted]
    Free -- No --> PP[Booking.create! pending_payment expires_at = 35min]
    PP --> Notif[entry.status = notified]
    Notif --> Banner[Site-wide checkout banner via Turbo Streams]
    PP --> Expire{Pays within 35 min?}
    Expire -- Yes --> Webhook[Stripe webhook confirms booking]
    Webhook --> Conv2[entry.status = converted]
    Expire -- No --> Abandon[entry.status = abandoned]
    Abandon --> WN2[WaitlistNotifier.call tier — promote next]
```

---

## 1d. Live update channels (Turbo Streams + ActionCable)

| Stream name | Subscribed on | Broadcast when | Payload |
|---|---|---|---|
| `event_{id}_seats` | Event show page | `tickets_sold` changes on a tier; pending booking created or status changes | Replace `tier_seats_{tier_id}` partial |
| `user_{id}_tickets` | My Tickets page and layout | Ticket `cancelled_at` changes | Replace `ticket_row_{ticket_id}` partial |
| `user_{id}_notifications` | Layout (all pages) | Waitlist promotion | Append toast partial to `#toasts` |

Production uses Solid Cable (`adapter: postgresql`) to share broadcasts across Puma workers. Development uses `async` (single-process only).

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

1. **Organizer publishes an event:** Sign up as organizer → Create event (title, venue, date, capacity) → Add ticket tiers (name, capacity, price) → Upload venue booking proof → Submit for review → Wait for admin approval (status visible on My account). If rejected, update the submission and resubmit.

2. **Admin reviews an event:** Admin dashboard → Events → Pending → open event → preview authorization document → Approve (publishes immediately) or Reject (enter a reason; organizer is notified and can resubmit).

3. **Attendee books a free ticket:** Events → open event → set quantities → Book tickets → booking confirmed immediately → My Tickets shows Booking ID and one Ticket ID per seat.

4. **Attendee books a paid ticket:** Events → open event → set quantities → Book tickets → redirected to Stripe Checkout → enter card details → pay → Stripe webhook fires → booking confirmed, tickets issued → My Tickets shows confirmed booking.
   - If the attendee clicks Back or Cancel on Stripe without paying: they land on the booking page. Click **Cancel checkout** to release the seat immediately, or wait — the reservation expires automatically after 35 minutes.

5. **Attendee cancels a confirmed ticket:** My Tickets → expand ticket list → Cancel ticket.
   - **Free ticket:** cancelled immediately, seat released.
   - **Paid ticket:** Stripe partial refund issued first; if the refund fails, the cancellation is aborted and the seat is not lost. On success, `tickets_sold` decrements, the seat is released, and the waitlist is notified.
   - If the cancelled ticket was the last active ticket in the booking, the booking itself is cancelled and moves to the Cancelled tab.

6. **Attendee cancels a pending checkout:** My Tickets → Pending checkouts → Open booking → Cancel checkout. The Stripe Checkout Session is expired, the booking is cancelled, and the reserved seat is released immediately (triggering waitlist promotion).

7. **Attendee joins the waitlist and is promoted:**
   - Sold-out tier shows **Join waitlist** → click it → added to the FIFO queue.
   - When a seat opens (cancellation or checkout expiry):
     - **Free tier:** a confirmed ticket is created immediately and appears in My Tickets. An in-app toast notifies the attendee.
     - **Paid tier:** a 35-minute reservation is created. A banner appears on every page of the site with a **Complete checkout** button and countdown. The attendee must pay within 35 minutes or the seat is released to the next person in the queue.
   - To leave the waitlist: event page → **Leave** button next to the tier.

8. **Organizer checks attendees in:** Event page or My account → **Check In Attendees** (approved events only).
   - **Scan QR:** tap Start scanning → point phone camera at attendee's QR → result appears automatically → tap **Scan Next**.
   - **Ticket ID / attendee search:** type a Ticket ID (e.g. `#00042`) or attendee name/email → select the ticket → press **CHECK IN**.
   - **Results:** ✓ CHECKED IN (with "x / y tickets checked in" and timestamp), ⚠ ALREADY CHECKED IN (original time shown), ✕ INVALID TICKET, ✕ WRONG EVENT, ✕ NOT VALID.
   - Counts and ticket list update live every 5 seconds across all devices scanning for the same event.

10. **Discovering similar events (recommender system):** When an attendee or visitor opens an event page, a **Similar Events** section appears at the bottom showing up to 4 other approved, upcoming events with seats available. Events are ranked by TF-IDF cosine similarity on their title and description text — title terms are weighted double. The section is hidden if no similar events exist. Clicking a card navigates to that event's page. No user action is needed; it is fully automatic.

9. **Requesting admin access:** Navigate to `/admin-access-requests/new` → fill in name, email, password, and reason → submit. A designated admin reviewer sees the request in the Admin → Access Requests queue → reviews and approves (creates the account) or rejects (with a note). After approval the applicant can log in immediately with the email and password they chose.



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
