# Debug Pointers

Useful information for developers debugging specific parts of the codebase. Each section describes the problem area, what has already been tried, and the known fix or workaround.

---

## Stripe Webhooks Not Received in Development

**Symptom:** Payment completes on Stripe but the booking stays `pending_payment`. No webhook POST appears in the Rails log.

**Root cause:** Stripe cannot reach `localhost`. Webhooks must be forwarded via the Stripe CLI.

**Fix:**
```bash
stripe listen --forward-to localhost:3000/stripe/webhook
```

Copy the `whsec_...` signing secret it prints and set it as `STRIPE_WEBHOOK_SECRET` in your `.env` file. Restart the Rails server after changing `.env`.

**Check:** `stripe events list --limit 5` in a separate terminal shows recent events. If `checkout.session.completed` appears but the booking is still pending, check that `STRIPE_WEBHOOK_SECRET` matches what `stripe listen` printed. Signature verification failures return HTTP 400; booking-processing failures are logged and return HTTP 422. The configured route is singular: `POST /stripe/webhook`.

---

## ActionCable WebSocket Not Connecting

**Symptom:** Live seat count updates and waitlist toasts do not appear without a page reload. Browser Network tab shows no WebSocket connection to `/cable`.

**Root cause 1:** The `/cable` route is not mounted. Check `config/routes.rb` for:
```ruby
mount ActionCable.server => "/cable"
```

**Root cause 2:** `app/channels/application_cable/connection.rb` or `channel.rb` is missing.

**Root cause 3:** In development, the `async` adapter only works within the same OS process. If you use `bin/dev` with multiple processes (Puma + CSS watcher), broadcasts from one process are not received by browsers connected to another.

**Fix for development:** Use `bin/rails server` (single process) when testing live updates. The `async` adapter is single-process by design.

**Fix for production:** `config/cable.yml` uses `adapter: postgresql`, which shares broadcasts across Puma workers through the PostgreSQL database.

---

## QR Codes Stop Working After Rotating SECRET_KEY_BASE

**Symptom:** All existing QR codes scan as "Invalid ticket" after `SECRET_KEY_BASE` is rotated.

**Root cause:** Each ticket's QR credential is derived using HMAC-SHA256 with a key generated from Rails' `secret_key_base` and the ticket's stored nonce. Changing the key changes the credential for every ticket.

**Fix:** Rotating the key invalidates credentials by design. Coordinate the rotation and ticket re-issuance with the project maintainer before changing `SECRET_KEY_BASE` in a live deployment. The current code does not provide a re-issuance migration.

---

## `bin/rails db:seed` Raises "Non-sudo Account Exists" Error

**Symptom:**
```
RuntimeError: The development sudo email already belongs to a non-sudo account
```

**Root cause:** The email `sudo_user@bookmyevent.com` already exists in the development database with a non-sudo role (e.g. from a previous seed run before the sudo role was added).

**Fix:**
```bash
bin/rails runner "User.find_by(email: 'sudo_user@bookmyevent.com')&.destroy"
bin/rails db:seed
```

Or reset the development database entirely:
```bash
bin/rails db:reset
```
