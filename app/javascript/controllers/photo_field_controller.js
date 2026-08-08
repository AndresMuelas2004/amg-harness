import { Controller } from "@hotwired/stimulus"

// Photo capture for a `has_many_attached :photos` input (see app/views/foods/_form).
// Previews each freshly-picked file with its own remove control, capped at `max`.
// Progressive enhancement: the native multiple file input still works without JS.
export default class extends Controller {
  static targets = ["input", "placeholder", "grid", "add", "icon", "extract"]
  static values = { max: { type: Number, default: 4 }, removeLabel: String }

  preview() {
    this.render()
  }

  remove(event) {
    const index = Number(event.currentTarget.dataset.index)
    const kept = new DataTransfer()
    Array.from(this.inputTarget.files).forEach((file, i) => {
      if (i !== index) kept.items.add(file)
    })
    this.inputTarget.files = kept.files
    this.render()
  }

  // Rebuild the grid from the current selection. When nothing is picked we fall
  // back to whatever the server rendered (the empty tile, or stored photos on edit).
  render() {
    const files = Array.from(this.inputTarget.files).slice(0, this.maxValue)
    if (this.inputTarget.files.length > this.maxValue) this.capInput(files)
    // Reading a label only works on files sitting in the input, so the action
    // appears exactly when there are some — on edit too, where the stored photos
    // are pictures on screen, not files to send.
    this.extractTarget.hidden = files.length === 0
    if (files.length === 0) return

    this.gridTarget.replaceChildren(...files.map((file, i) => this.thumb(file, i)))
    this.placeholderTarget.hidden = true
    this.gridTarget.hidden = false
    this.addTarget.hidden = false
  }

  capInput(files) {
    const capped = new DataTransfer()
    files.forEach((file) => capped.items.add(file))
    this.inputTarget.files = capped.files
  }

  thumb(file, index) {
    const figure = document.createElement("figure")
    figure.className = "photo-field__item"

    const img = document.createElement("img")
    img.className = "photo-field__preview"
    img.alt = ""
    const reader = new FileReader()
    reader.onload = (event) => { img.src = event.target.result }
    reader.readAsDataURL(file)

    const button = document.createElement("button")
    button.type = "button"
    button.className = "photo-field__remove"
    button.dataset.action = "photo-field#remove"
    button.dataset.index = index
    button.setAttribute("aria-label", this.removeLabelValue)
    button.append(this.iconTarget.content.cloneNode(true))

    figure.append(img, button)
    return figure
  }
}
