# ADR-003: Solid Cable (Postgres) for ActionCable in Production

**Status:** Accepted

## Context

Live seat count updates and waitlist toast notifications require server-pushed messages (Turbo Streams over ActionCable WebSockets). In production the app runs multiple Puma workers, so an in-process adapter cannot share broadcasts across workers.

## Decision

In the context of live seat and waitlist broadcasts across Puma workers, facing the need for a shared pub/sub backend without adding new infrastructure, we decided for Solid Cable (Postgres-backed ActionCable adapter) to achieve multi-process broadcasts using the existing database, accepting a small increase in database write load compared to Redis.

- Development uses the `async` adapter (single-process, no extra setup).
- Test uses the `test` adapter.
- Production uses `adapter: postgresql` with `channel_prefix: bookmyevent_production`.
- No Redis instance is required.

## Consequences

- Broadcast latency depends on Postgres polling frequency rather than Redis pub/sub push.
- For the expected traffic level this is acceptable and avoids provisioning a Redis service on Render.
- If traffic scales significantly, switching to Redis requires only a `cable.yml` change and adding the `redis` gem.
