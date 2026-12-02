import { Controller } from "@hotwired/stimulus"

// My Tickets QR viewer. Tickets are listed compactly; a ticket's QR is only
// fetched (from /my-tickets/:id/qr) when it is opened. Inside the viewer the
// attendee can step through the other tickets of the same booking with the
// arrow buttons, arrow keys or a swipe.
const SWIPE_MIN_PX = 40

export default class extends Controller {
  static targets = ["dialog", "image", "title", "meta", "nav", "position", "previous", "next", "ticket"]

  connect() {
    this.list = []
    this.index = 0
  }

  // A ticket's own "Show QR" button.
  open(event) {
    this.show(event.currentTarget)
  }

  // A booking's "Show QR codes" button: start at its first ticket.
  openFirst(event) {
    const first = this.ticketsFor(String(event.params.booking))[0]
    if (first) this.show(first)
  }

  previous() {
    if (this.index > 0) {
      this.index -= 1
      this.render()
    }
  }

  next() {
    if (this.index < this.list.length - 1) {
      this.index += 1
      this.render()
    }
  }

  backdropClose(event) {
    if (event.target === this.dialogTarget) this.dialogTarget.close()
  }

  // ---- private ----

  ticketsFor(bookingId) {
    return this.ticketTargets.filter((button) => button.dataset.ticketQrBookingParam === bookingId)
  }

  show(button) {
    this.list = this.ticketsFor(button.dataset.ticketQrBookingParam)
    this.index = Math.max(0, this.list.indexOf(button))
    this.render()

    const dialog = this.dialogTarget
    if (dialog.open || typeof dialog.showModal !== "function") return

    this.bindDialogEvents()
    dialog.showModal()
  }

  render() {
    const data = this.list[this.index]?.dataset
    if (!data) return

    this.imageTarget.src = data.ticketQrUrlParam
    this.imageTarget.alt = `QR code for ticket ${data.ticketQrCodeParam}`
    this.titleTarget.textContent = `Ticket ${data.ticketQrCodeParam}`
    this.metaTarget.textContent = `${data.ticketQrTierParam} · ${data.ticketQrStatusParam}`

    const many = this.list.length > 1
    this.navTarget.hidden = !many
    this.positionTarget.textContent = many ? `${this.index + 1} of ${this.list.length}` : ""
    this.previousTarget.disabled = this.index === 0
    this.nextTarget.disabled = this.index === this.list.length - 1
  }

  bindDialogEvents() {
    if (this.dialogBound) return
    this.dialogBound = true

    const dialog = this.dialogTarget
    dialog.addEventListener("keydown", (event) => {
      if (event.key === "ArrowLeft") this.previous()
      if (event.key === "ArrowRight") this.next()
    })
    dialog.addEventListener("touchstart", (event) => {
      this.touchX = event.changedTouches[0].clientX
    }, { passive: true })
    dialog.addEventListener("touchend", (event) => {
      if (this.touchX === undefined) return
      const delta = event.changedTouches[0].clientX - this.touchX
      this.touchX = undefined
      if (delta > SWIPE_MIN_PX) this.previous()
      if (delta < -SWIPE_MIN_PX) this.next()
    }, { passive: true })
    // Don't leave the credential image in the page once closed.
    dialog.addEventListener("close", () => this.imageTarget.removeAttribute("src"))
  }
}
