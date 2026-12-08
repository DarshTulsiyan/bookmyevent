# Sprint reviews

Use each review to demonstrate working features, discuss progress toward the Product Goal, and agree on backlog changes. Record the date, attendees, feedback, and decisions. Hold the retrospective after the review. The [weekly history](weekly_scrum_history.md) provides the commit-backed progress and engineering issues for both sprint windows.

## Sprint 1 — Core event booking

**Progress toward the Product Goal:** Account access, organizer events and tiers, public browsing, moderation, booking IDs/ticket IDs, and sold-out handling were integrated. See [Sprint 1 increment](increments.md#sprint-1).

**Demonstration sequence:** Organizer creates an event and tiers; admin reviews it; attendee finds it and books; My Tickets shows identifiers. Also demonstrate unauthorized moderation and a full-tier booking failure. Use the actual release being reviewed: venue-proof submission is part of the later workflow.

**Review record:** Sprint 1 work was integrated from 28 October through 2 November. PRs #4, #5, #7, #9, #12, #13, #14, and #15 identify the feature milestones. All six developers were present, per project-owner confirmation.

**Follow-up work:** Venue proof, role workspaces, pricing, payment, and event operations. Professor feedback led to adding US-19 (admin access request and promotion) and US-20 (sudo role access) to Sprint 2. The resulting backlog items and issue links are in [user_stories.md](user_stories.md).

## Sprint 2 — Payment and event operations

**Progress toward the Product Goal:** Venue proof, controlled tier pricing, Stripe Sandbox checkout, reservations, QR check-in, sales reporting, cancellation, waitlist, recommendations, and access-request workflows were integrated. See [Sprint 2 increment](increments.md#sprint-2).

**Demonstration sequence:** Submit proof and approve an event; show reviewed price controls; book a paid tier and confirm through a signed webhook; show tickets and dashboard totals; cancel a ticket and show waitlist promotion; check in a valid QR and reject a duplicate. Demonstrate failed/cancelled checkout and unauthorized access as well.

**Review record:** Sprint 2 feature integration ran from 15 November through 3 December, with documentation closeout on 7 December. PRs #38, #40, #50, #51, #52, #58, #59, #62, #63, #65, and #67 identify the milestones. All six developers were present, per project-owner confirmation. Demonstrations should include a hosted payment and webhook check before release acceptance.

## Feedback and decision log

Record feedback and decisions for each sprint:

| Sprint / review period | Stakeholders | Feedback / opportunity | Decision and Product Goal impact | Backlog item and priority change | Owner / link |
|---|---|---|---|---|---|
| 1 — 24 October–2 November | Professor / product stakeholder | Feedback requested administrator access support and a way to test all role workspaces | Add controlled admin-request approval and development sudo workspace access to Sprint 2 | US-19 and US-20 added, totaling 5 points | Team / issues #73 and #74 |
| 2 — 3 November–3 December | Professor / product stakeholder | Review the delivered booking lifecycle, role flows, and operational support features | Keep issue links and implementation evidence aligned with the final stories | Sprint 2 remains 30 points across 12 stories | Team / PR #75 and weekly history |

Update [backlog.md](backlog.md) and the project board after agreeing on changes.
