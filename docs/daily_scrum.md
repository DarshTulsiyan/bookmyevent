# Daily Scrum and development updates

## Daily meeting log

Keep the Daily Scrum to 15 minutes at the same time and place each working day. Discuss progress, blockers, and the next day's plan. Update the Sprint Backlog after the meeting.

**Format:** A brief daily coordination on progress, blockers, and the next action; use the team's agreed time and channel.
**Developers:** Darsh, Tanvi, Ankita, Yash, Varsha, and Bhagavatiraj.

The dated team updates and weekly meeting notes are maintained in
[weekly_scrum_history.md](weekly_scrum_history.md). That record connects work
to commit and PR history, records the full six-person attendance roster as
confirmed by the project owner, and lists next actions and engineering rationale.

| Date / sprint | Time / location | Attended / absent | Progress | Next action and owner | Blocker | Meeting / tracker link |
|---|---|---|---|---|---|---|
| Weekly summaries | See [weekly_scrum_history.md](weekly_scrum_history.md) | All six present | Feature progress summarized from dated commits and merged PRs | Follow-up actions are listed at the end of each weekly section | Blockers and fixes are recorded with the affected work | PR, commit, and issue links are used where available |

## Development updates

These updates summarize development progress as of each reporting date. They
describe work visible in the branch history, not an assertion that each date
was a separate meeting.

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

## Follow-up ideas

| Reporting date | Possible next step |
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

Record agreed actions and owners in the daily meeting log.
