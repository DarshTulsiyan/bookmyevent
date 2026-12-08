# ADR-006: FIFO Waitlist Ordered by created_at

**Status:** Accepted

## Context

When a seat opens on a sold-out tier, one waiting attendee should be promoted. The promotion order should be fair and free of race conditions.

## Decision

In the context of waitlist promotion, facing the choice between a stored position column and timestamp ordering, we decided for ordering `waiting` entries by `created_at` (FIFO) to achieve a simple, race-condition-free queue, accepting that two entries created in the same millisecond could be ordered arbitrarily.

- No position column is stored, so there is no race condition assigning position numbers.
- `WaitlistEntry.waiting_fifo` = `waiting.order(:created_at)`.
- A unique partial index on `(user_id, ticket_tier_id) WHERE status IN (0,1)` prevents a user from holding more than one active slot per tier.

## Consequences

- Promotion order is deterministic and fair in the common case.
- Sub-millisecond ties are resolved by database row order, which is acceptable given the event scale.
- Maintaining a position column would require re-numbering on every leave, introducing lock contention.
