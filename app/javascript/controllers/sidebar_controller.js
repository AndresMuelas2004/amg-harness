import { Controller } from "@hotwired/stimulus"

// Collapses the desktop sidebar to an icon rail. Progressive enhancement:
// with JS off the sidebar simply stays expanded and nav still works.
export default class extends Controller {
  static classes = ["collapsed"]

  toggle() {
    this.element.classList.toggle(this.collapsedClass)
  }
}
