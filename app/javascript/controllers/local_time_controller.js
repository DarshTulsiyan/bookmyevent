import { Controller } from "@hotwired/stimulus"

// Converts <time data-local-time-target="time" datetime="ISO8601"> elements
// to the visitor's local timezone. Falls back gracefully if JS is off.
//
// Usage: attach to any ancestor element (e.g. <body>) so every <time>
// on the page is converted in one controller instance.
//
// Or attach to a specific container:
//   <div data-controller="local-time">
//     <time data-local-time-target="time" datetime="<%= event.starts_at.iso8601 %>">...</time>
//   </div>

export default class extends Controller {
  static targets = ["time"]

  connect() {
    this.convertAll()
  }

  // Also called when Turbo swaps in new frames
  timeTargetConnected() {
    this.convertAll()
  }

  convertAll() {
    this.timeTargets.forEach((el) => this.convert(el))
  }

  convert(el) {
    const iso = el.getAttribute("datetime")
    if (!iso) return

    const date = new Date(iso)
    if (isNaN(date.getTime())) return

    const format = el.dataset.localTimeFormat || "long"
    el.textContent = this.format(date, format)
    el.title = date.toLocaleString(undefined, { timeZoneName: "long" })
  }

  format(date, style) {
    if (style === "short") {
      // "Wed, Dec 3 · 9:00 AM"
      return date.toLocaleDateString(undefined, {
        weekday: "short",
        month:   "short",
        day:     "numeric",
      }) + " · " + date.toLocaleTimeString(undefined, {
        hour:   "numeric",
        minute: "2-digit",
      })
    }

    // "long" (default) — "Wednesday, December 3, 2026 at 9:00 AM"
    return date.toLocaleDateString(undefined, {
      weekday: "long",
      year:    "numeric",
      month:   "long",
      day:     "numeric",
    }) + " at " + date.toLocaleTimeString(undefined, {
      hour:   "numeric",
      minute: "2-digit",
    })
  }
}
