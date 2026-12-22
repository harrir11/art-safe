import { Controller } from "@hotwired/stimulus"

// Hides and shows the sidebar. A cookie remembers the choice so the server
// renders the next page the same way, without a flash.
export default class extends Controller {
  static targets = ["panel", "button"]

  toggle() {
    const hidden = !this.panelTarget.hidden
    this.panelTarget.hidden = hidden
    this.buttonTarget.setAttribute("aria-expanded", String(!hidden))
    this.buttonTarget.textContent = hidden ? "Show menu" : "Hide menu"
    document.cookie = `sidebar=${hidden ? "hidden" : "shown"}; path=/; max-age=31536000; samesite=lax`
  }
}
