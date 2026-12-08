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