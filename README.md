# BookMyEvent

BookMyEvent is a Ruby on Rails web application for publishing events and booking tickets. Organizers create events and ticket tiers, admins review and approve them, and attendees browse, book, and manage their tickets.

## Features

- Sign up as an attendee or organizer; admin accounts provisioned via seed.
- Organizers create events with ticket tiers (free or paid) and upload venue proof for admin review.
- Admins approve or reject events with a reason; approved events are published to the public listing.
- Attendees browse, search, sort, and filter approved events; book one or more tiers in a single checkout.
- **Free bookings** confirm immediately with one ticket per seat.
- **Paid bookings** go through Stripe Sandbox Checkout; seats are held for 35 minutes while payment is in progress.
- Attendees view all bookings and individual ticket QR codes on My Tickets.
- Per-ticket cancellation with automatic partial Stripe refund for paid tickets.
- Waitlist for sold-out tiers: free tier promotions auto-confirm; paid tier promotions hold the seat for 35 minutes with a site-wide checkout banner.
- Live seat count updates and waitlist notifications via Turbo Streams and ActionCable WebSockets.
- Organizers check in attendees by scanning QR codes, entering a Ticket ID, or searching by name or email.
- Duplicate check-in prevention with atomic conditional `UPDATE`.
- Recommender system showing similar events on each event page.
- Light/dark theme, responsive layout, mobile navigation, and live event search.
- Development sudo account with access to all three role workspaces.

## Documentation

| Document | Location |
|---|---|
| This README (Technical setup and deployment) | `README.md` |
| System architecture and design decisions | `docs/design.md` |
| User guide (all roles) | `docs/user_guide.md` |
| Architecture Decision Records | `docs/adr/` |
| Debug pointers | `docs/debug_pointers.md` |
| Product backlog | `docs/backlog.md` |
| User stories | `docs/user_stories.md` |
| Planning and backlog | `docs/planning.md`, `docs/backlog.md`, `docs/sprint_backlogs.md` |
| Sprint records and engineering history | `docs/sprint_reviews.md`, `docs/daily_scrum.md`, `docs/weekly_scrum_history.md`, `docs/retrospective.md` |
| Delivery and verification | `docs/increments.md`, `docs/project_checklist.md`, `docs/burndown.md` |

## Requirements

- Ruby **4.0.10** (see `.ruby-version`)
- Ruby on Rails **8.1.4**
- Bundler compatible with the lockfile
- PostgreSQL (running locally or via `DATABASE_URL`)
- [Stripe CLI](https://stripe.com/docs/stripe-cli) for local webhook forwarding (paid features only)

## Environment Variables

| Variable | Required | Description |
|---|---|---|
| `SECRET_KEY_BASE` | Production | Rails secret key. Rotating this invalidates all existing QR codes. |
| `STRIPE_SECRET_KEY` | Paid features | Stripe sandbox secret key (`sk_test_...`). |
| `STRIPE_WEBHOOK_SECRET` | Paid features | Webhook signing secret from `stripe listen` or the Stripe dashboard (`whsec_...`). |
| `APP_BASE_URL` | Paid features | Full base URL used to build Stripe success/cancel redirect URLs (e.g. `https://bookmyevent-v7g5.onrender.com`). |
| `DEV_DATABASE_URL` | Development (optional) | Override the default local PostgreSQL connection for development. |
| `DATABASE_URL` | Production | Full PostgreSQL connection string on Render. |
| `ADMIN_EMAIL` | Production (first deploy) | Email for the initial admin account. Remove after first seed. |
| `ADMIN_PASSWORD` | Production (first deploy) | Password for the initial admin account. Remove after first seed. |
| `ADMIN_NAME` | Production (optional) | Display name for the initial admin. Defaults to `BookMyEvent Admin`. |

Create a `.env` file in the project root for local development (this file is not committed):

```
STRIPE_SECRET_KEY=sk_test_...
STRIPE_WEBHOOK_SECRET=whsec_...
APP_BASE_URL=http://localhost:3000
```

## Installation and Setup

### 1. Clone and enter the project

```bash
git clone https://github.com/DarshTulsiyan/bookmyevent.git
cd bookmyevent
```

### 2. Install Ruby and dependencies

Confirm the correct Ruby version is active (`ruby -v` should show `4.0.10`). Install Bundler if needed, then install the locked dependencies:

```bash
gem install bundler
bundle install
```

### 3. Start PostgreSQL

On macOS with Homebrew:

```bash
brew install postgresql@16
brew services start postgresql@16
```

If PostgreSQL is already installed, start your existing server instead.

### 4. Set up the database

```bash
bin/rails db:prepare
bin/rails db:seed
```

`db:prepare` creates the databases and runs all migrations. `db:seed` provisions the local admin and sudo accounts:

| Role | Email | Password |
|---|---|---|
| Admin | `admin@bookmyevent.com` | `admin@123` |
| Sudo | `sudo_user@bookmyevent.com` | `sudo@123` |

These credentials are for local development only and are never provisioned in production.

### 5. Set up Stripe (paid ticket features)

Install the [Stripe CLI](https://stripe.com/docs/stripe-cli), then in a separate terminal:

```bash
stripe listen --forward-to localhost:3000/stripe/webhook
```

Copy the `whsec_...` signing secret it prints and add it to your `.env` file as `STRIPE_WEBHOOK_SECRET`.

## Running the Application

```bash
bin/dev
```

Open [http://localhost:3000](http://localhost:3000). Press `Ctrl+C` to stop.

For live Stripe webhook forwarding during development, run `stripe listen ...` in a second terminal (see above).

## Running Tests

Prepare the test database, then run both suites:

```bash
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec cucumber
```

Run a specific file or feature:

```bash
bundle exec rspec spec/services/ticket_canceller_spec.rb
bundle exec cucumber features/ticket_cancellation.feature
```

Coverage is reported by SimpleCov at `coverage/index.html` after a full test run.

## Project Structure

```text
app/
  models/           User, Event, TicketTier, Booking, BookingItem, Ticket, WaitlistEntry
  controllers/      Request handling and authorization
  services/         TicketCanceller, WaitlistNotifier, StripeCheckout, StripeCheckoutCancellation,
                    EventRecommender, TicketCheckInService
  views/            ERB templates
  channels/         ApplicationCable::Connection and Channel (ActionCable)
  javascript/       Stimulus controllers (countdown, local_time, waitlist, etc.)
config/
  routes.rb         All routes including ActionCable mount point
  cable.yml         async (dev), test, postgresql Action Cable adapter (production)
  database.yml      PostgreSQL connection config
db/
  migrate/          All migrations in chronological order
  seeds.rb          Local dev admin and sudo provisioning; production admin provisioning
spec/               RSpec unit and request tests, FactoryBot factories
features/           Cucumber scenarios and step definitions
docs/               Design, user guide, ADRs, backlog, debug pointers
```

## Deployment (Render)

Render hosts the deployed application. Confirm the service's configured deploy branch and latest deployment status in the Render dashboard before treating a push as deployed.

Required environment variables on Render:
- `DATABASE_URL` — set automatically by Render's PostgreSQL add-on.
- `SECRET_KEY_BASE` — generate with `bin/rails secret`.
- `STRIPE_SECRET_KEY` — Stripe sandbox secret key.
- `STRIPE_WEBHOOK_SECRET` — from the Stripe dashboard webhook endpoint.
- `APP_BASE_URL` — e.g. `https://bookmyevent-v7g5.onrender.com` (no trailing slash).

For the first deploy, also set `ADMIN_EMAIL`, `ADMIN_PASSWORD`, and optionally `ADMIN_NAME`, then run `bin/rails db:seed` once from the Render shell. Remove these variables afterwards.

The development admin and sudo accounts are created only in the development environment. Production admin provisioning is opt-in through the variables above. The current local sudo seed uses fixed development credentials; it is not a production account.

Add the Stripe webhook endpoint in the Stripe dashboard pointing to `https://your-app.onrender.com/stripe/webhook` and select the `checkout.session.completed` and `checkout.session.expired` events.

## Deployed Application

[https://bookmyevent-v7g5.onrender.com](https://bookmyevent-v7g5.onrender.com)

## About

Software Engineering Project 2.
