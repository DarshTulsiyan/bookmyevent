# ADR-007: Static Opaque QR Credentials per Ticket

**Status:** Accepted

## Context

Each ticket needs a unique QR code for event check-in. The QR must be unguessable, must not leak personal data, and must work offline (e.g. as a screenshot). Check-in must be single-use and concurrent-scan-safe.

## Decision

In the context of QR-based event check-in, facing the need for secure, offline-capable, single-use admission, we decided for static HMAC-keyed credentials to achieve security without server round-trips during display, accepting that rotating `SECRET_KEY_BASE` invalidates all existing QR codes.

- Each ticket stores a random 144-bit nonce (`qr_nonce`) and the SHA-256 digest of its credential (`qr_digest`).
- The credential is `BME1-` + HMAC-SHA256(nonce, `SECRET_KEY_BASE`).
- The QR code contains only the credential string — no IDs, emails, or URLs.
- Lookup is by digest; a malformed credential is rejected before the database is queried.
- Check-in uses a conditional `UPDATE WHERE checked_in_at IS NULL` so two simultaneous scans can only produce one success.

## Consequences

- Rotating `SECRET_KEY_BASE` requires re-issuing all ticket QR codes.
- A database leak alone cannot forge QR codes (the server key is also needed).
- The QR is static; anyone who photographs it can use it, but single-use limits the damage to one entry.
