import { Controller } from "@hotwired/stimulus"

// Periodically refreshes a patient's queue position card from the server
export default class extends Controller {
  static values = {
    url: String,
    interval: { type: Number, default: 30000 },
    live: { type: Boolean, default: true }
  }

  connect() {
    if (this.liveValue) {
      this.timer = setInterval(() => this.refresh(), this.intervalValue)
    }
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  async refresh() {
    try {
      const response = await fetch(this.urlValue, { headers: { "Accept": "text/html" } })
      if (response.ok) {
        this.element.innerHTML = await response.text()
      }
    } catch {
      // Network hiccup — keep showing the last known state, retry on next tick
    }
  }
}
