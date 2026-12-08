# ADR-008: Server-Rendered HTML with Turbo Streams

**Status:** Accepted

## Context

The app needs interactive UI features (live seat counts, in-app notifications, ticket row updates) without the full complexity of a separate JavaScript front-end framework.

## Decision

In the context of building an interactive booking UI, facing the choice between a JS-heavy SPA and server-rendered HTML, we decided for Rails server-rendered ERB with Hotwire (Turbo Drive, Turbo Streams, Stimulus) to achieve a dynamic UI with one codebase and straightforward testability, accepting a less rich client-side experience than a dedicated SPA.

- Turbo Drive handles full-page navigation without full reloads.
- Turbo Streams over ActionCable push seat count updates, ticket row updates, and toast notifications to subscribed users without polling.
- Stimulus controllers handle interactive widgets (QR scanner, quantity stepper, filters, countdown).
- RSpec request specs and Cucumber feature tests cover all workflows without a JS browser in most cases.

## Consequences

- Adding very complex client-side interactivity (e.g. a drag-and-drop seating plan) would require a heavier JavaScript approach.
- Server-rendered pages are easier to test, accessible by default, and work without JavaScript for basic browsing.
- Turbo Streams require ActionCable (WebSocket), which needs HTTPS in production and the PostgreSQL Action Cable adapter for multi-process deployments.
