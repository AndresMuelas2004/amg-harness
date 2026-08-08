import { Controller } from "@hotwired/stimulus"

// Keeps the conversation pinned to the latest message as content streams in.
export default class extends Controller {
  connect() {
    this.scroll()
    this.observer = new MutationObserver(() => this.scroll())
    this.observer.observe(this.element, { childList: true, subtree: true, characterData: true })
  }

  disconnect() {
    this.observer?.disconnect()
  }

  scroll() {
    window.scrollTo({ top: document.body.scrollHeight })
  }
}
