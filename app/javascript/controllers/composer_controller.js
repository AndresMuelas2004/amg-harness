import { Controller } from "@hotwired/stimulus"

// Clears the composer input once a message has been submitted, and keeps focus so
// the user can keep typing. Enter submits natively (single-line input).
export default class extends Controller {
  static targets = ["input"]

  clear() {
    this.inputTarget.value = ""
    this.inputTarget.focus()
  }
}
