# ADR-001: Pessimistic DB Locking for Ticket Bookings and Cancellations

**Status:** Accepted

## Context

Two attendees can attempt to book the last available seat simultaneously. Without coordination, both could pass the "seats available" check and create tickets beyond capacity. The same race condition applies to per-ticket cancellation, where multiple cancel requests on the same booking could corrupt the booking total or ticket count.

## Decision

In the context of preventing overselling and double-cancellation, facing concurrent booking and cancellation requests, we decided for pessimistic row-level locking (`SELECT … FOR UPDATE` via `with_lock` and `lock!`) to achieve inventory consistency, accepting that bookings for the same tier are serialised.

- `Booking.reserve!` locks tier rows in ascending `id` order before decrementing `seats_left`.
- `TicketCanceller#call` acquires locks in the fixed order: ticket → booking → tier.
- Locks are always acquired in the same order across all code paths to prevent deadlocks.
- A database check constraint (`tickets_sold <= capacity`) is a last line of defence.

## Consequences

- Bookings for the same tier are processed one at a time, adding latency under high concurrency.
- The approach is simpler than a reservation/expiry system and gives users an immediate, synchronous response.
- Deadlocks are prevented by the consistent lock ordering.
