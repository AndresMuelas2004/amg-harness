import { Controller } from "@hotwired/stimulus"

// A flash toast that dismisses itself after a delay, or when its close button is
// pressed. Motion is skipped under prefers-reduced-motion.
export default class extends Controller {
  static values = { delay: { type: Number, default: 4500 } }

  connect() {
    this.timeout = setTimeout(() => this.dismiss(), this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  dismiss() {
    clearTimeout(this.timeout)

    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
      this.element.remove()
      return
    }

    this.element.classList.add("toast--leaving")
    this.element.addEventListener("transitionend", () => this.element.remove(), { once: true })
    setTimeout(() => this.element.remove(), 400)
  }
}
