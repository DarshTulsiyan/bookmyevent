# Deployment

BookMyEvent runs on [Render](https://render.com). This page explains how production is set up and which outside services it depends on.

**Live app:** https://bookmyevent-v7g5.onrender.com

## Overview

| Piece | Service | Notes |
|---|---|---|
| Web app | Render Web Service (native Ruby) | Rails 8.1 on Ruby 4.0.10, served by Puma. Deploys automatically on each push to `main`. |
| Database | Render PostgreSQL | Connected through `DATABASE_URL`. |
| Real-time updates | Same PostgreSQL database | Action Cable uses the `postgresql` adapter, so seat and waitlist broadcasts reach every Puma worker. |
| File storage | Backblaze B2 (S3-compatible API) | Stores organizer authorization documents uploaded through Active Storage. |
| Payments | Stripe (Sandbox / test mode) | Uses Checkout Sessions, webhooks and refunds. |
| CI | GitHub Actions | `.github/workflows/ci.yml` runs Brakeman, bundler-audit, importmap audit and RuboCop. |

```mermaid
flowchart LR
    User((Browser)) --> Web[Render Web Service<br/>Rails + Puma]
    Web --> DB[(Render PostgreSQL<br/>data + Action Cable)]
    Web --> B2[(Backblaze B2<br/>uploaded documents)]
    Web -->|create Checkout Session / refund| Stripe[Stripe Sandbox]
    Stripe -->|POST /stripe/webhook| Web
    GitHub[GitHub main] -->|auto-deploy| Web
```

## 1. Web service

On Render, create a **Web Service** from the GitHub repository with these settings:

- **Runtime:** Ruby
- **Branch:** `main` (auto-deploy on)
- **Build command:** `./bin/render-build.sh`
- **Start command:** `bundle exec puma -C config/puma.rb`

On every deploy, `bin/render-build.sh` does the following:

1. `bundle install`
2. `bin/rails assets:precompile` and `bin/rails assets:clean`
3. `bin/rails db:migrate`
4. `bin/rails db:seed` (production seeds only create the admin account, and only when `ADMIN_EMAIL` and `ADMIN_PASSWORD` are set)

Production uses the in-process `:async` Active Job adapter and `:memory_store` for caching, so no separate worker service or Redis instance is needed.

## 2. PostgreSQL

1. Create a **PostgreSQL** instance on Render in the same region as the web service.
2. Copy its **Internal Database URL** into the web service as `DATABASE_URL`.

`config/database.yml` reads production settings from `DATABASE_URL`. Migrations run during every build. The same database also serves as the Action Cable pub/sub backend (`config/cable.yml`), so no extra setup is needed for it.

## 3. File storage (Backblaze B2)

Render's disk is wiped on each deploy, so uploaded files are kept in Backblaze B2 instead. The `backblaze` service in `config/storage.yml` connects to it through the S3-compatible API (`aws-sdk-s3` gem), and production selects it with `config.active_storage.service = :backblaze`.

1. In Backblaze, create a **private** bucket.
2. Create an application key with read/write access to that bucket.
3. Set the following on the web service:

| Variable | Example |
|---|---|
| `B2_BUCKET` | `bookmyevent-docs` |
| `B2_REGION` | `us-east-005` |
| `B2_S3_ENDPOINT` | `https://s3.us-east-005.backblazeb2.com` |
| `B2_KEY_ID` | application key ID |
| `B2_APPLICATION_KEY` | application key |

The bucket stays private. Files are served only through the app, which checks permissions first. Admins can preview them inline with `?view=1` or download them.

## 4. Stripe (Sandbox)

Paid ticket tiers go through Stripe Checkout, using test mode only.

1. In the Stripe Dashboard (test mode), copy the secret key (`sk_test_...`) into `STRIPE_SECRET_KEY`.
2. Set `APP_BASE_URL` to the Render URL with no trailing slash. The app uses it to build the success and cancel redirect URLs.
3. Under **Developers → Webhooks**, add an endpoint:
   - **URL:** `https://bookmyevent-v7g5.onrender.com/stripe/webhook`
   - **Events:** `checkout.session.completed`, `checkout.session.expired`
4. Copy that endpoint's signing secret (`whsec_...`) into `STRIPE_WEBHOOK_SECRET`.

The app verifies each webhook signature before it confirms a booking or releases seats. Ticket cancellations and pending-checkout cancellations call the Stripe API directly (refunds and session expiry) with the same secret key.

To test payments, use the Stripe test card `4242 4242 4242 4242` with any future expiry date and any CVC.

**Local development:** forward webhooks with the Stripe CLI and use the `whsec_...` value it prints:

```bash
stripe listen --forward-to localhost:3000/stripe/webhook
```

## 5. Environment variables

Set these under the web service's **Environment** tab. Never commit them to the repository.

| Variable | Purpose |
|---|---|
| `DATABASE_URL` | Render PostgreSQL connection string |
| `SECRET_KEY_BASE` | Rails secret (generate with `bin/rails secret`). Rotating it invalidates all existing ticket QR codes. |
| `STRIPE_SECRET_KEY` | Stripe sandbox secret key |
| `STRIPE_WEBHOOK_SECRET` | Stripe webhook signing secret |
| `APP_BASE_URL` | Public app URL for Stripe redirects |
| `B2_BUCKET`, `B2_REGION`, `B2_S3_ENDPOINT`, `B2_KEY_ID`, `B2_APPLICATION_KEY` | Backblaze B2 storage |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD`, `ADMIN_NAME` (optional) | First admin account. Set these for the first deploy, then remove them. |

## 6. First deploy checklist

1. Create the PostgreSQL instance and the web service, then set every variable listed above.
2. Deploy. The build migrates the database and seeds the admin account.
3. Remove `ADMIN_EMAIL`, `ADMIN_PASSWORD` and `ADMIN_NAME`.
4. Add the Stripe webhook endpoint and set `STRIPE_WEBHOOK_SECRET`.
5. Smoke-test the live site:
   - log in as admin
   - create and approve an event
   - make a free booking and a paid booking
   - upload a document
   - check in a ticket with its QR code
