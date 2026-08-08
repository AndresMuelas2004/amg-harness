import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Broadcasts sent while the cable is down (phone in the background, a deploy, a
// server restart) are gone for good — the answer sits in the database but never
// reaches the screen. When the stream source regains its subscription, refresh
// the page so the conversation repaints from the server. The first connection
// after a page load is not a recovery and must not refresh.
export default class extends Controller {
  static targets = [ "source" ]

  connect() {
    this.wasConnected = this.sourceConnected()
    this.everConnected = this.wasConnected
    this.observer = new MutationObserver(() => this.sync())
    this.observer.observe(this.sourceTarget, { attributes: true, attributeFilter: [ "connected" ] })
  }

  disconnect() {
    this.observer?.disconnect()
  }

  sync() {
    const connected = this.sourceConnected()
    if (connected === this.wasConnected) return

    this.wasConnected = connected
    if (connected && this.everConnected) Turbo.visit(window.location.href, { action: "replace" })
    this.everConnected = this.everConnected || connected
  }

  sourceConnected() {
    return this.sourceTarget.hasAttribute("connected")
  }
}
