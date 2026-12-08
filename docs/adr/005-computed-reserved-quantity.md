# ADR-005: Computed reserved_quantity Instead of a Stored Column

**Status:** Accepted

## Context

Paid bookings hold seats while the user is in Stripe Checkout. These reservations must be visible in the seat count so other users cannot overbook. The reservation expires after 35 minutes.

## Decision

In the context of showing accurate seat availability including pending checkouts, facing the need to account for time-limited reservations, we decided for a computed `reserved_quantity` method (a live SQL aggregation) rather than a stored counter to achieve always-current reservation counts, accepting an extra query on each seat check.

```ruby
def reserved_quantity
  booking_items
    .joins(:booking)
    .where(bookings: { status: "pending_payment" })
    .where("bookings.expires_at > ?", Time.current)
    .sum(:quantity)
end
```

`seats_left = capacity - tickets_sold - reserved_quantity`

## Consequences

- No background job or cleanup is needed to expire reservations; `reserved_quantity` stops counting a booking the moment `expires_at` passes.
- The seat count is always accurate on page load, even if no webhook has fired yet.
- Live Turbo Stream updates are broadcast when a `pending_payment` booking is created or its status changes (not when `expires_at` passes silently), so a brief lag is possible between automatic expiry and the live display updating. A page reload always shows the correct count.
