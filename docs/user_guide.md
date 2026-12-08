# BookMyEvent — User Guide

BookMyEvent is a web application for publishing and booking event tickets. This guide covers every role: **Attendee**, **Organizer**, **Admin**, and **Sudo** (development only).

---

## Getting an Account

Open the app and click **Sign up**. Enter your name, email address, and password, then choose your role:

- **Attendee** — browse events and book tickets.
- **Organizer** — create events and manage ticket tiers.

Admin accounts cannot be created through sign-up; they are provisioned separately. After signing up you are logged in automatically.

---

## Attendees

### Browsing Events

Click **Events** in the navigation bar to see all approved, upcoming events. Each card shows the event title, date, venue, and remaining seats.

- Use the **search bar** to filter by event name instantly.
- Use the **sort** control to order by soonest date or most seats available.
- Toggle between **grid** (card) and **list** (compact row) views.
- Click an event card to open the full event page.

### Booking Tickets

On an event page, the **Reserve your spot** panel on the right lists all ticket tiers with their price and seats remaining.

1. Use the **+** and **−** buttons to choose how many tickets you want from each tier.
2. The order summary updates live as you adjust quantities.
3. Click **Book tickets**.

**Free events** — your booking is confirmed immediately. You are taken to My Tickets.

**Paid events** — you are taken to a Stripe Checkout page. Enter your card details and complete payment. Your booking is confirmed when payment succeeds and your tickets appear in My Tickets.

If you click **Back** or **Cancel** on the Stripe page without paying, you return to the booking page. Click **Cancel checkout** to release the reserved seats immediately, or wait — the reservation expires automatically after 35 minutes.

**Sold-out tiers** show a **Sold Out** badge. If all tiers are sold out you cannot book, but you can join the waitlist (see below).

### Waitlist

When a tier is sold out, a **Join waitlist** button appears. Clicking it adds you to the queue for that tier (one spot per person per tier).

- **Free tier** — if a seat opens up, you receive a confirmed ticket immediately and can see it in My Tickets.
- **Paid tier** — if a seat opens up, you receive a 35-minute reservation. A banner appears at the top of every page with a **Complete checkout** button and a countdown timer. You must pay within 35 minutes to keep the seat.
- If your paid reservation expires without payment, your spot is released to the next person in the queue.
- To leave the waitlist, click **Leave** on the event page.

### My Tickets

Click **My Tickets** in the navigation bar.

- Bookings are grouped into **Upcoming**, **Past**, and **Cancelled** tabs.
- Each booking shows the event title, date, venue, tier summary, and total ticket count.
- Click **Show QR codes** to open the QR viewer for that booking. Use the arrow buttons, arrow keys, or swipe to move between tickets.
- Expand the **ticket list** below a booking card to see each individual ticket with its ID, tier, and status.
- Click **Copy** next to a Ticket ID to copy it to the clipboard.
- Click **Cancel ticket** on any upcoming confirmed ticket to cancel it. Paid tickets are refunded to your original payment method. If the ticket was the last one in a booking, the booking is also cancelled and moves to the Cancelled tab.

**Pending checkouts** appear in a separate panel at the top of My Tickets. Click **Open booking** to continue to the Stripe Checkout page, or use the **Cancel checkout** button on the booking page to release the reserved seats.

---

## Organizers

### Creating an Event

1. Click **Create event** in the navigation bar (organizer accounts only).
2. Fill in the title, description, venue, date and time, and total capacity.
3. Click **Save**. The event is created with status **Draft**.

### Adding Ticket Tiers

After saving, the event edit page shows a **Ticket tiers** section.

- Click **Add tier** to create a tier. Enter a name, capacity, and price (enter `0` for free).
- Tier capacities cannot exceed the event's total capacity.
- Click **Save tier** to add it. Tiers appear immediately without a page reload.
- To update a tier, edit its fields and click **Save**.
- To delete a tier, click **Delete** (not available if tickets have already been sold).

### Submitting for Review

Once your event and tiers are ready, upload a venue booking proof (PDF, JPG, or PNG, up to 10 MB) on the event edit page, then click **Submit for review**. The event status changes to **Pending Review**. Admins can then review the event and its private proof document.

Your event remains hidden from the public until an admin approves it.

If the admin rejects the event they will provide a reason. Update or replace the document and resubmit.

### Checking In Attendees

On the event page or your organizer dashboard, click **Check in attendees** (available for approved events).

The check-in dashboard shows:
- Checked-in / remaining / total ticket counts.
- A **Scan QR** panel (requires HTTPS or localhost; the browser asks for camera permission the first time).
- A **Ticket ID** search box.
- An **Attendee** search box (search by name or email).

**QR scan** — point the phone camera at the attendee's QR code. The result appears automatically.

**Ticket ID / attendee search** — type a Ticket ID (e.g. `#00042`) or the attendee's name or email. Click the ticket row, review the details, then press **CHECK IN**.

Results:
- ✓ **Checked in** — success, with the attendee's booking progress (e.g. "2 / 4 tickets checked in").
- ⚠ **Already checked in** — shows the original check-in time.
- ✕ **Invalid ticket** — QR code or ID not recognised.
- ✕ **Wrong event** — ticket belongs to a different event.
- ✕ **Not valid** — booking is not confirmed, or the event is not approved.

The counts and ticket list update live every 5 seconds so multiple organizers scanning on different devices all see the same state.

### Organizer Dashboard

Click **My account** to see your events with their title, date, status, capacity, and attendee count. Click an event to open its edit page or check-in dashboard.

### Sales Dashboard

On an event's edit page or organizer dashboard, click **Sales** to see:
- Total confirmed revenue and tickets sold.
- Reserved seats from pending checkouts (not yet confirmed).
- Per-tier breakdown: sales count, revenue, and remaining seats.

---

## Admins

### Admin Dashboard

Click **Admin** in the navigation bar.

The overview shows:
- Total users, total events, and total registrations.
- Counts broken down by event status (pending, published, rejected) and user role.

### Reviewing Events

Navigate to **Events → Pending** to see events awaiting approval.

Click an event to open its detail page. You can preview the uploaded venue booking proof document here.

- Click **Approve** to publish the event. It becomes visible in the public event listing immediately.
- Click **Reject** to hide the event. You must enter a reason; the organizer can see it and resubmit.

Events that have been approved or rejected appear under the **Published** and **Rejected** tabs respectively.

### Managing Users

Navigate to **Users** to see all registered accounts with their name, email, role, and status (active / suspended).

---

## Sudo (Development Only)

The sudo account is a development-only role that can open the Admin, Attendee, and Organizer workspaces from one login, without maintaining separate accounts.

Development seed credentials in the current branch:
- Email: `sudo_user@bookmyevent.com`
- Password: `sudo@123`

The sudo account's organizer workspace is scoped to events it owns — it cannot access other organizers' events.

The sudo account is never provisioned in production.

Run `bin/rails db:seed` in the development environment to create the account.
The current `db/seeds.rb` stores these credential values directly; the US-20
acceptance criterion calls for `SUDO_EMAIL` and `SUDO_PASSWORD` configuration,
so the code and story should be reconciled before claiming that criterion is
implemented. Do not reuse this development account on a deployed environment.

## Local administrator

The development seed creates the designated admin reviewer account:

- Email: `admin@bookmyevent.com`
- Password: `admin@123`

This account is development-only. Production provisioning follows the
`ADMIN_EMAIL`, `ADMIN_PASSWORD`, and optional `ADMIN_NAME` environment-variable
path described in the repository README and seed implementation.

---

## Frequently Asked Questions

**Can I book tickets for sold-out events?**
Not directly. You can join the waitlist for a sold-out tier and be notified automatically if a seat opens up.

**How do I get a refund?**
Cancel an individual ticket from My Tickets before the event starts. Paid tickets are refunded to your original payment method via Stripe. The refund appears within a few business days depending on your bank.

**Can I cancel a ticket after the event has started?**
No. Cancellation is only available while the event is in the future and the ticket has not been checked in.

**My QR code doesn't scan. What do I do?**
Make sure your screen brightness is turned up and hold the phone steady. The organizer can also check you in by entering your Ticket ID manually.

**I went to Stripe but didn't pay. What happens to my seat?**
Your seat is held for 35 minutes. You can go back to the booking page and click **Cancel checkout** to release it immediately, or it will be released automatically when the timer expires.

**Why can't I see my event on the public listing?**
Events are hidden until an admin approves them. Check your event's status on My account. If your event was rejected, the reason is shown there — update your submission and resubmit.
