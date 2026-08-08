import { Controller } from "@hotwired/stimulus"

// Auto-saves a single-field form as you type (debounced) and on blur, so no
// manual save button is needed. It submits over Turbo — `update` answers 204 and
// the page never navigates — and a brief "Guardado ✓" confirms. The fallback
// submit is hidden on connect: with JS off it stays, keeping the field saveable.
export default class extends Controller {
  static targets = ["fallback", "status"]
  static values = { delay: { type: Number, default: 800 } }

  connect() {
    if (this.hasFallbackTarget) this.fallbackTarget.style.display = "none"
    this.field = this.element.querySelector("textarea")
    this.lastSaved = this.field ? this.field.value : null
  }

  schedule() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.save(), this.delayValue)
  }

  saveNow() {
    clearTimeout(this.timer)
    this.save()
  }

  // Only submit when the value actually changed, so a focus/blur or an idle
  // debounce never fires a redundant save.
  save() {
    if (this.field && this.field.value === this.lastSaved) return
    this.lastSaved = this.field ? this.field.value : null
    this.element.requestSubmit()
  }

  // Turbo finished the auto-save: flash a brief confirmation, then fade it.
  saved() {
    if (!this.hasStatusTarget) return
    this.statusTarget.hidden = false
    clearTimeout(this.hideTimer)
    this.hideTimer = setTimeout(() => { this.statusTarget.hidden = true }, 2000)
  }
}
