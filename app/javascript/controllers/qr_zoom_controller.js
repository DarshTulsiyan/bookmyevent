import { Controller } from "@hotwired/stimulus"

// Shows a ticket's QR code large, on white, in the shared #qr-zoom-dialog,
// so it is easy for the organizer's camera to read off a phone screen.
export default class extends Controller {
  static values = { code: String }

  open() {
    const dialog = document.getElementById("qr-zoom-dialog")
    const svg = this.element.querySelector("svg")
    if (!dialog || typeof dialog.showModal !== "function" || !svg) return

    const copy = svg.cloneNode(true)
    copy.setAttribute("class", "qr-zoom__svg")
    dialog.querySelector("[data-qr-zoom-slot]").replaceChildren(copy)
    dialog.querySelector("[data-qr-zoom-label]").textContent = `Ticket ${this.codeValue}`

    // Tapping outside the code closes it.
    dialog.onclick = (event) => { if (event.target === dialog) dialog.close() }
    dialog.showModal()
  }
}
