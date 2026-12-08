# ADR-002: Stripe Sandbox for Payments

**Status:** Accepted

## Context

Paid ticket tiers require a payment flow. We need a realistic checkout experience for testing without processing real money. The app must handle asynchronous payment confirmation (webhooks) and partial refunds.

## Decision

In the context of paid ticket bookings, facing the need for a realistic and testable payment flow, we decided for Stripe Sandbox (test mode) with Checkout Sessions to achieve a production-equivalent payment experience, accepting that real production keys will be required before going live.

- `Booking.reserve!` creates a `pending_payment` booking that holds seats via `reserved_quantity` (a computed column, not stored).
- `StripeCheckout` creates a Checkout Session with `expires_at` aligned to the booking's 35-minute window.
- A `checkout.session.completed` webhook handled by `StripeWebhooksController` verifies the signature, records an idempotent webhook receipt, confirms the booking, creates tickets, and increments `tickets_sold`.
- A `checkout.session.expired` webhook sets the booking to `expired` and releases the reserved seat.
- Idempotency keys (`booking-checkout-{id}`, `refund-ticket-{id}`) prevent duplicate charges or refunds.
- Only `sk_test_` keys are accepted; live mode is explicitly rejected.

## Consequences

- Payment secrets (`STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `APP_BASE_URL`) must be in environment variables.
- Local development requires the Stripe CLI to forward webhooks: `stripe listen --forward-to localhost:3000/stripe/webhook`.
- Switching to live mode requires only replacing the environment variables.
