# ADR-004: Soft-Delete Tickets on Cancellation

**Status:** Accepted

## Context

When an attendee cancels a ticket, we need to release the seat, process a refund, and keep an audit trail. Deleting the ticket row loses the history needed for refund records and dispute resolution.

## Decision

In the context of per-ticket cancellation, facing the need for an audit trail alongside seat release, we decided for soft-deletion (setting `cancelled_at` timestamp) to achieve a complete history of every ticket, accepting that queries must filter by `cancelled_at IS NULL` to find active tickets.

- `Ticket` has a `cancelled_at` datetime column (nullable).
- `scope :active` filters to `cancelled_at: nil`.
- `Booking` has `has_many :active_tickets` for counts and display.
- Cancelled tickets appear in My Tickets under a "Cancelled" tab with a strikethrough badge; QR and cancel button are hidden.
- If the last active ticket in a booking is cancelled, the booking itself is set to `cancelled` with a `cancelled_at` timestamp.

## Consequences

- The full history of what was booked and cancelled is retained for refund records.
- Application code must use the `active` scope wherever only live tickets are relevant.
- Database queries on tickets include cancelled rows unless scoped explicitly.
