# Daily Scrum and development updates

## Daily meeting record

The professor requires a Daily Scrum at the same time and place every working day, lasting at most 15 minutes, with all developers participating and an actionable plan for the next day. This file provides the recording format. The existing dated development updates below do not prove daily meetings or attendance.

**Actual recurring time/timezone and place/channel:** team confirmation needed.
**Participants to account for:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj.
**Working-day calendar and attendance evidence:** original calendar/chat/tracker links needed.

Use one row per working day, including days with no commits. Record absences truthfully. A blocker is not assumed absent just because no commit mentions it.

| Date / sprint | Start–end / location | Attended / absent | Progress toward Sprint Goal | Next day: action and owner | Blocker / follow-up | Meeting and tracker links |
|---|---|---|---|---|---|---|
| Original records needed | | | | | | |

Update the [Sprint Backlog](sprint_backlogs.md) after the meeting. Longer technical discussions can follow separately.

## Existing dated development updates

The following updates were reconstructed from repository history and were previously stored in `sprint_reviews.md`. They are progress summaries, not Sprint Review minutes. Their dates are reporting dates and may summarize earlier commits.

| Date | Update |
|---|---|
| **9 November 2026** | We had the core flows working, including login, event creation, ticket booking, admin approval, and sold-out handling. We also added sudo-role access rules and separate role workspaces. |
| **11 November 2026** | We added the Render build script and production database configuration. We addressed deployment configuration issues and added admin provisioning and local sudo-account setup. |
| **13 November 2026** | Deployment configuration and sudo access were the latest completed changes. No further implementation commits were recorded since the previous update. |
| **16 November 2026** | We added authorization-document uploads for event review and updated the related tests. We also improved the event-management UI and added logging to help investigate upload failures. |
| **18 November 2026** | Authorization-document submission and the updated UI were in place. Admin-access requests had been introduced, with the public request form and review flow still to be completed. |
| **20 November 2026** | We added the public admin-access request form so users could request access through the application. |
| **23 November 2026** | We added designated-admin review of access requests and similar-event recommendations. We also updated Ruby to 4.0.10 and configured combined RSpec and Cucumber coverage reporting. |
| **25 November 2026** | Event recommendations and coverage reporting were implemented. Our next focus was ticket-tier pricing and the booking payment flow. |
| **27 November 2026** | We added ticket prices to organizer forms and event pages, with model and request tests. We also expanded admin-access tests and added local sudo credentials. |
| **30 November 2026** | We integrated price-edit restrictions, event withdrawal and resubmission, and Stripe Sandbox checkout. Paid bookings now reserve seats and receive tickets after verified payment. We also added checkout cancellation, organizer QR check-in, and the initial sales dashboard. |
| **2 December 2026** | We integrated the organizer sales dashboard and improved ticket QR display. We added ticket cancellation, waitlist handling, and live seat updates, along with supporting tests. |
| **4 December 2026** | We merged the cancellation and waitlist work and refined the cancelled-ticket views. We fixed timezone handling, expanded test coverage, and configured PostgreSQL-backed broadcasts for the deployed application. |

## Suggested follow-up, not historical meeting decisions

| Reporting date | Next action suggested by the work at that point |
|---|---|
| 9 November | Verify role access and prepare deployment configuration. |
| 11 November | Smoke-check the hosted application and provisioning. |
| 13 November | Continue venue-proof submission and review work. |
| 16 November | Verify upload access and complete admin-request UI. |
| 18 November | Complete the public request form and reviewer workflow. |
| 20 November | Finish designated-admin review and authorization tests. |
| 23 November | Review recommendations and record suite coverage. |
| 25 November | Implement tier prices and validations. |
| 27 November | Verify reviewed-price restrictions and checkout dependencies. |
| 30 November | Test payment webhooks, cancellation, QR entry, and dashboard integration. |
| 2 December | Finish cancellation/waitlist failure paths and live-update verification. |
| 4 December | Capture final quality results and production smoke checks. |

Original meeting notes should replace suggested follow-up with what the team actually agreed. Missing working-day records remain evidence gaps.
