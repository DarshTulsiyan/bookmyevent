import { Controller } from "@hotwired/stimulus"

// Organizer QR scanner for the event check-in page — hands-free:
//
// * The camera starts as soon as the page opens. The browser asks for camera
//   permission the first time; after that it starts straight away. The Start
//   button only appears if the camera could not start (permission denied,
//   no camera, or the page is not on HTTPS).
// * After each result the scanner resumes by itself (RESUME_AFTER_MS) and the
//   result stays visible until the next scan. Scan Next resumes immediately.
// * Rear camera (facingMode: "environment"), video only — no microphone.
// * One request at a time; the camera pauses while a result is shown, so the
//   same frame cannot fire several check-ins.
// * The same QR is ignored for REPEAT_WINDOW_MS, so a ticket still held in
//   front of the camera is not re-sent and reported as "already checked in".
// * The camera is released when the tab is hidden or the page is left, and
//   restarts when the organizer comes back.
// * The server decides everything; this only sends the scanned text.
const RESUME_AFTER_MS = 2500
const POLL_INTERVAL_MS = 5000
const REPEAT_WINDOW_MS = 10000

export default class extends Controller {
  static targets = ["reader", "start", "stop", "message", "result", "checkedIn", "remaining", "total"]
  static values = {
    url: String,
    statusUrl: String,
    cursor: String,
    pollInterval: { type: Number, default: POLL_INTERVAL_MS },
    autostart: { type: Boolean, default: true }
  }

  connect() {
    this.busy = false
    this.running = false
    this.starting = null
    this.lastToken = null
    this.lastAt = 0
    this.onVisibility = () => this.visibilityChanged()
    document.addEventListener("visibilitychange", this.onVisibility)
    this.startPolling()

    if (!this.cameraSupported()) {
      this.startTarget.disabled = true
      this.say("Camera scanning needs HTTPS and a browser with camera access. Use Ticket ID search instead.")
      return
    }

    // Don't open the camera for Turbo's cached preview of this page.
    if (this.autostartValue && !document.documentElement.hasAttribute("data-turbo-preview")) {
      this.start()
    }
  }

  disconnect() {
    document.removeEventListener("visibilitychange", this.onVisibility)
    clearTimeout(this.resumeTimer)
    this.stopPolling()
    this.stop({ quiet: true })
  }

  // ---- Live updates from other devices -----------------------------------
  // Every few seconds, ask the server for totals and the tickets checked in
  // since the last poll (on any device), and update the counts and rows.

  startPolling() {
    if (!this.hasStatusUrlValue || this.pollTimer) return
    this.pollTimer = setInterval(() => this.poll(), this.pollIntervalValue)
  }

  stopPolling() {
    clearInterval(this.pollTimer)
    this.pollTimer = null
  }

  async poll() {
    if (this.polling || document.hidden) return
    this.polling = true

    try {
      const url = new URL(this.statusUrlValue, window.location.origin)
      if (this.cursorValue) url.searchParams.set("since", this.cursorValue)

      const response = await fetch(url, {
        credentials: "same-origin",
        headers: { Accept: "application/json" },
        cache: "no-store"
      })

      // Logged out or no longer this organizer's event: stop asking.
      if (response.redirected || [401, 403, 404].includes(response.status)) {
        this.stopPolling()
        return
      }
      if (!response.ok) return // e.g. 429 — try again next tick

      const data = await response.json()
      if (data.cursor) this.cursorValue = data.cursor
      const ids = Array.isArray(data.checked_in_ticket_ids) ? data.checked_in_ticket_ids : []
      ids.forEach((id) => this.updateTicketRow(String(id), { force: false }))
      if (data.stats) this.setStats(data.stats.checked_in, data.stats.remaining, data.stats.total)
    } catch (_error) {
      // Offline for a moment — the next tick retries.
    } finally {
      this.polling = false
    }
  }

  cameraSupported() {
    return window.isSecureContext && !!navigator.mediaDevices?.getUserMedia
  }

  async start() {
    if (this.running || this.starting) return this.starting

    this.starting = this.openCamera()
    try {
      await this.starting
    } finally {
      this.starting = null
    }
  }

  async openCamera() {
    this.startTarget.disabled = true
    this.say("Starting camera…")

    try {
      const { Html5Qrcode, Html5QrcodeSupportedFormats } = await import("html5-qrcode")
      if (!this.element.isConnected) return

      this.readerTarget.textContent = ""
      this.scanner ||= new Html5Qrcode(this.readerTarget.id, {
        formatsToSupport: [Html5QrcodeSupportedFormats.QR_CODE],
        // Native BarcodeDetector (Chrome on Android/macOS) is faster and more
        // tolerant of blur than the JS decoder; falls back automatically.
        experimentalFeatures: { useBarCodeDetectorIfSupported: true },
        verbose: false
      })

      await this.scanner.start(
        { facingMode: "environment" },
        {
          fps: 15,
          // Most cameras default to 640x480, where a phone-screen QR is only a
          // few pixels per square. Ask for HD (video only, no audio).
          videoConstraints: {
            facingMode: "environment",
            width: { ideal: 1280 },
            height: { ideal: 720 }
          },
          // Scan most of the frame so the QR doesn't have to be centred.
          qrbox: (width, height) => {
            const size = Math.max(200, Math.floor(Math.min(width, height) * 0.85))
            return { width: size, height: size }
          }
        },
        (text) => this.detected(text),
        () => {} // per-frame "no QR found" — ignore
      )

      this.running = true
      this.startTarget.hidden = true
      this.stopTarget.hidden = false
      this.say("Scanning — point the camera at a ticket QR code.")

      // The page was left while the camera was starting.
      if (!this.element.isConnected) await this.releaseCamera()
    } catch (_error) {
      this.startTarget.hidden = false
      this.startTarget.disabled = false
      this.stopTarget.hidden = true
      this.say("Could not start the camera. Allow camera access and tap Start scanning, or use Ticket ID search.")
    }
  }

  async stop({ quiet = false } = {}) {
    clearTimeout(this.resumeTimer)
    if (this.starting) await this.starting.catch(() => {})
    if (!this.scanner || !this.running) return

    await this.releaseCamera()

    if (!quiet && this.element.isConnected) {
      this.startTarget.hidden = false
      this.startTarget.disabled = false
      this.stopTarget.hidden = true
      this.say("Camera paused. Tap Start scanning to continue.")
    }
  }

  async releaseCamera() {
    this.running = false
    try {
      await this.scanner.stop()
      this.scanner.clear()
    } catch (_error) {
      // already stopped
    }
  }

  // Release the camera in background tabs; reopen it when the organizer returns
  // (unless they paused it themselves).
  visibilityChanged() {
    if (document.hidden) {
      if (this.running) {
        this.resumeOnReturn = true
        this.stop({ quiet: true })
      }
    } else if (this.resumeOnReturn) {
      this.resumeOnReturn = false
      this.start()
    }
  }

  // Scan Next button: clear the result and resume now.
  next() {
    this.resultTarget.innerHTML = ""
    this.resume()
  }

  // Automatic resume keeps the last result on screen until the next scan.
  resume() {
    clearTimeout(this.resumeTimer)
    this.lastAt = Date.now() // keep ignoring the code that is probably still in frame

    if (this.running) {
      try { this.scanner.resume() } catch (_error) { /* not paused */ }
      this.say("Scanning — point the camera at a ticket QR code.")
    } else if (this.cameraSupported()) {
      this.start()
    }
  }

  scheduleResume() {
    clearTimeout(this.resumeTimer)
    this.resumeTimer = setTimeout(() => this.resume(), RESUME_AFTER_MS)
  }

  async detected(text) {
    const now = Date.now()
    if (this.busy) return
    if (text === this.lastToken && now - this.lastAt < REPEAT_WINDOW_MS) return

    this.busy = true
    this.lastToken = text
    this.lastAt = now

    try { this.scanner.pause(true) } catch (_error) { /* not scanning */ }
    this.say("Checking ticket…")

    try {
      const body = new FormData()
      body.append("qr_token", text)

      const response = await fetch(this.urlValue, {
        method: "POST",
        body,
        credentials: "same-origin",
        headers: {
          Accept: "text/html",
          "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]')?.content || ""
        }
      })

      if (response.redirected || [401, 403, 404].includes(response.status)) {
        // Don't keep scanning into a dead session.
        this.say("Your session expired or you no longer manage this event. Reload the page.")
        return
      }
      if (response.status === 429) {
        this.say("Too many scans in a short time. Resuming shortly…")
        this.resultTarget.replaceChildren()
        this.scheduleResume()
        return
      }

      // Server-rendered partial; all values are escaped by Rails.
      this.resultTarget.innerHTML = await response.text()
      this.updateStats()
      this.say("Next scan starts automatically…")
      this.scheduleResume()
    } catch (_error) {
      this.say("Network error. Check your connection — retrying shortly…")
      this.lastToken = null // allow the same ticket to be retried
      this.scheduleResume()
    } finally {
      this.busy = false
    }
  }

  updateStats() {
    const data = this.resultTarget.querySelector("[data-checkin-result]")?.dataset
    if (!data) return

    this.updateTicketRow(data.checkedInTicketId)
    if (data.checkedIn === undefined) return

    this.setStats(data.checkedIn, data.remaining, data.total)
  }

  setStats(checkedIn, remaining, total) {
    if (checkedIn === undefined || checkedIn === null) return

    this.checkedInTargets.forEach((el) => { el.textContent = checkedIn })
    this.remainingTargets.forEach((el) => { el.textContent = remaining })
    this.totalTargets.forEach((el) => { el.textContent = total })
  }

  // Mark a ticket's row in the ticket list as checked in and flash it.
  // Polling passes force: false so rows that already show Checked In are left
  // alone (each poll re-sends check-ins from the last few seconds).
  updateTicketRow(ticketId, { force = true } = {}) {
    if (!ticketId || !/^\d+$/.test(ticketId)) return

    const row = this.element.querySelector(`tr[data-checkin-ticket-id="${ticketId}"]`)
    const cell = row?.querySelector("[data-checkin-status]")
    if (!cell) return

    const alreadyShown = row.dataset.checkedIn === "true"
    if (alreadyShown && !force) return

    const badge = document.createElement("span")
    badge.className = "badge badge-approved"
    badge.textContent = "Checked In"
    cell.replaceChildren(badge)
    row.dataset.checkedIn = "true"

    row.classList.remove("is-just-checked-in")
    void row.offsetWidth // restart the highlight animation
    row.classList.add("is-just-checked-in")
  }

  say(message) {
    if (this.hasMessageTarget) this.messageTarget.textContent = message
  }
}
