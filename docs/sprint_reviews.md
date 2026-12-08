# Sprint reviews

A Sprint Review presents the usable Increment to stakeholders, discusses progress toward the Product Goal, and adjusts the Product Backlog. The professor requires at least the TA or instructor to attend. It is the penultimate sprint event, followed by the retrospective.

The earlier dated coding updates have moved to [daily_scrum.md](daily_scrum.md). The summaries below are based on implemented features and PRs; they do not establish that a review meeting occurred.

## Sprint 1 — Core event booking

**Progress toward the Product Goal:** Account access, organizer events and tiers, public browsing, moderation, booking IDs/ticket IDs, and sold-out handling were integrated. See [Sprint 1 increment](increments.md#sprint-1).

**Demonstration sequence:** Organizer creates an event and tiers; admin reviews it; attendee finds it and books; My Tickets shows identifiers. Also demonstrate unauthorized moderation and a full-tier booking failure. Use the actual release being reviewed: venue-proof submission is part of the later workflow.

**Review evidence:** Actual date/time, location, developer attendance, TA/instructor attendee, demo revision/deployment, and notes or communication link are not recorded here and must be supplied from original records.

**Feedback and backlog adjustment:** Later work includes proof uploads, role workspaces, pricing, payment, and operational features. Git history establishes implementation, but does not establish that these were requested in this review. Link the actual feedback before attributing any of these items to stakeholders.

## Sprint 2 — Payment and event operations

**Progress toward the Product Goal:** Venue proof, controlled tier pricing, Stripe Sandbox checkout, reservations, QR check-in, sales reporting, cancellation, waitlist, recommendations, and access-request workflows were integrated. See [Sprint 2 increment](increments.md#sprint-2).

**Demonstration sequence:** Submit proof and approve an event; show reviewed price controls; book a paid tier and confirm through a signed webhook; show tickets and dashboard totals; cancel a ticket and show waitlist promotion; check in a valid QR and reject a duplicate. Demonstrate failed/cancelled checkout and unauthorized access as well.

**Review evidence:** Actual date/time, location, developer attendance, TA/instructor attendee, demo revision/deployment, and original feedback link still need team confirmation. Production payment/webhook configuration should be verified during the demonstration.

## Feedback and decision log

Complete this from actual notes, for each sprint:

| Sprint / review date | Stakeholder and attendance evidence | Feedback / opportunity | Decision and Product Goal impact | Backlog item and priority change | Owner / evidence link |
|---|---|---|---|---|---|
| 1 — original record needed | | | | | |
| 2 — original record needed | | | | | |

If there was no scope change, record the actual decision to retain the backlog and its reason. Do not create feedback or attendance retrospectively. Update [backlog.md](backlog.md) and the tracker after recording real decisions.
