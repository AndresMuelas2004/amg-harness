import { Controller } from "@hotwired/stimulus"

// Inline reference editor for a meal's text. A native <textarea> sits over a
// highlight backdrop: you type the meal freely, and once a word reaches the
// threshold (3 letters) matching catalog foods surface as suggestions. Picking
// one replaces the word with the food's full name, marks it blue, and records a
// reference (a linked meal_item with the span it covers) as nested-attributes
// hidden fields. Character offsets in the textarea map 1:1 to text_start/length.
export default class extends Controller {
  static targets = ["input", "backdrop", "suggestions", "refs"]
  static values = { catalog: Array, hint: String, unlink: String, threshold: { type: Number, default: 3 } }

  connect() {
    this.seq = 0
    this.active = -1
    this.refs = this.seedRefs()
    this.lastValue = this.inputTarget.value
    this.autogrow()
    this.renderRefs()
    this.renderBackdrop()
  }

  // Read the server-rendered reference seeds into state, then own the container.
  seedRefs() {
    return Array.from(this.refsTarget.querySelectorAll("[data-ref]")).map((node) => ({
      key: this.seq++,
      id: node.dataset.id || null,
      foodId: node.dataset.foodId,
      name: node.dataset.name,
      start: Number(node.dataset.start),
      length: Number(node.dataset.length),
      destroyed: false
    }))
  }

  // --- Typing ---

  onInput() {
    const [changeStart, oldEnd, newLen] = this.diff(this.lastValue, this.inputTarget.value)
    this.applyEdit(changeStart, oldEnd, newLen)
    this.lastValue = this.inputTarget.value
    this.autogrow()
    this.renderRefs()
    this.renderBackdrop()
    this.updateSuggestions()
  }

  onCaret() {
    this.updateSuggestions()
  }

  onScroll() {
    this.backdropTarget.scrollTop = this.inputTarget.scrollTop
    this.backdropTarget.scrollLeft = this.inputTarget.scrollLeft
  }

  onBlur() {
    // Delay so a suggestion tap (which blurs the textarea) still registers.
    this.blurTimer = setTimeout(() => this.hideSuggestions(), 150)
  }

  onKeydown(event) {
    if (!this.suggestionsOpen) return
    const rows = this.suggestionRows
    if (event.key === "ArrowDown") {
      event.preventDefault()
      this.setActive((this.active + 1) % rows.length)
    } else if (event.key === "ArrowUp") {
      event.preventDefault()
      this.setActive((this.active - 1 + rows.length) % rows.length)
    } else if (event.key === "Enter") {
      event.preventDefault()
      const row = rows[this.active] || rows[0]
      if (row) this.pickFood(row.dataset.foodId, row.dataset.name)
    } else if (event.key === "Escape") {
      this.hideSuggestions()
    }
  }

  // --- Suggestions ---

  updateSuggestions() {
    const { word } = this.wordAt(this.inputTarget.value, this.inputTarget.selectionStart)
    if (word.length < this.thresholdValue) return this.hideSuggestions()

    const ql = word.toLowerCase()
    const matches = this.catalogValue
      .filter((food) => food.name.toLowerCase().includes(ql))
      .slice(0, 5)

    if (matches.length === 0) return this.hideSuggestions()

    this.suggestionsTarget.replaceChildren(...matches.map((food) => this.suggestionRow(food)))
    this.active = 0
    this.setActive(0)
  }

  suggestionRow(food) {
    const row = document.createElement("button")
    row.type = "button"
    row.className = "sugg__row"
    row.setAttribute("role", "option")
    row.dataset.action = "mousedown->meal-items#pick"
    row.dataset.foodId = food.id
    row.dataset.name = food.name

    const name = document.createElement("span")
    name.className = "sugg__name"
    name.textContent = food.name
    row.append(name)

    const hint = document.createElement("span")
    hint.className = "sugg__hint"
    hint.textContent = this.hintValue
    row.append(hint)
    return row
  }

  pick(event) {
    event.preventDefault() // keep focus on the textarea; don't blur before we insert
    this.pickFood(event.currentTarget.dataset.foodId, event.currentTarget.dataset.name)
  }

  // Swap the typed word for the catalog food's full name and link it, so the blue
  // span covers that name. `name` is the catalog food's name; it also rides along
  // for the pill and the item's snapshot.
  pickFood(foodId, name) {
    clearTimeout(this.blurTimer)
    const text = this.inputTarget.value
    const { start, end } = this.wordAt(text, this.inputTarget.selectionStart)

    this.applyEdit(start, end, name.length) // shift/invalidate refs for the replacement
    const next = text.slice(0, start) + name + text.slice(end)
    this.inputTarget.value = next
    this.lastValue = next
    this.refs.push({ key: this.seq++, id: null, foodId, name, start, length: name.length, destroyed: false })

    const caret = start + name.length
    this.inputTarget.setSelectionRange(caret, caret)
    this.hideSuggestions()
    this.autogrow()
    this.renderRefs()
    this.renderBackdrop()
    this.inputTarget.focus()
  }

  removeRef(event) {
    const key = Number(event.currentTarget.closest("[data-ref]").dataset.key)
    const ref = this.refs.find((r) => r.key === key)
    if (!ref) return

    if (ref.id) ref.destroyed = true
    else this.refs = this.refs.filter((r) => r.key !== key)

    this.renderRefs()
    this.renderBackdrop()
    this.inputTarget.focus()
  }

  // --- Reference bookkeeping ---

  // A single contiguous edit replaced text[changeStart, oldEnd) with newLen chars.
  // Refs before it are untouched, refs after it shift, refs overlapping it lose
  // their word: an existing (saved) ref is marked for destroy, a fresh one dropped.
  applyEdit(changeStart, oldEnd, newLen) {
    const delta = newLen - (oldEnd - changeStart)
    this.refs = this.refs.filter((ref) => {
      if (ref.destroyed) return true
      const end = ref.start + ref.length
      if (end <= changeStart) return true
      if (ref.start >= oldEnd) { ref.start += delta; return true }
      if (ref.id) { ref.destroyed = true; return true }
      return false
    })
  }

  // Common-prefix / common-suffix diff of old vs new value → the changed span.
  diff(oldV, newV) {
    const max = Math.min(oldV.length, newV.length)
    let p = 0
    while (p < max && oldV[p] === newV[p]) p++
    let s = 0
    while (s < max - p && oldV[oldV.length - 1 - s] === newV[newV.length - 1 - s]) s++
    return [p, oldV.length - s, newV.length - s - p]
  }

  wordAt(text, caret) {
    let start = caret
    let end = caret
    while (start > 0 && !/\s/.test(text[start - 1])) start--
    while (end < text.length && !/\s/.test(text[end])) end++
    return { start, end, word: text.slice(start, end) }
  }

  // --- Rendering ---

  renderRefs() {
    const nodes = []
    let index = 0
    this.refs.forEach((ref) => {
      if (ref.destroyed && !ref.id) return
      nodes.push(this.refNode(ref, index++))
    })
    this.refsTarget.replaceChildren(...nodes)
  }

  refNode(ref, index) {
    const prefix = `meal_entry[meal_items_attributes][${index}]`
    const tag = document.createElement("span")
    tag.className = "ref-tag"
    tag.setAttribute("data-ref", "")
    tag.dataset.key = ref.key
    if (ref.destroyed) tag.hidden = true

    if (ref.id) tag.append(this.hidden(`${prefix}[id]`, ref.id))

    if (ref.destroyed) {
      tag.append(this.hidden(`${prefix}[_destroy]`, "1"))
      return tag
    }

    tag.append(
      this.hidden(`${prefix}[food_id]`, ref.foodId),
      this.hidden(`${prefix}[name]`, ref.name),
      this.hidden(`${prefix}[text_start]`, ref.start),
      this.hidden(`${prefix}[text_length]`, ref.length),
      this.hidden(`${prefix}[_destroy]`, "0")
    )

    const label = document.createElement("span")
    label.className = "ref-tag__label"
    label.textContent = ref.name
    tag.append(label)

    const remove = document.createElement("button")
    remove.type = "button"
    remove.className = "ref-tag__x"
    remove.dataset.action = "meal-items#removeRef"
    remove.setAttribute("aria-label", this.unlinkValue)
    remove.innerHTML =
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M6 6l12 12M18 6L6 18"/></svg>'
    tag.append(remove)
    return tag
  }

  renderBackdrop() {
    const text = this.inputTarget.value
    const active = this.refs
      .filter((ref) => !ref.destroyed && ref.length > 0)
      .sort((a, b) => a.start - b.start)

    let html = ""
    let cursor = 0
    active.forEach((ref) => {
      const stop = Math.min(ref.start + ref.length, text.length)
      if (ref.start < cursor || ref.start >= text.length) return
      html += this.escape(text.slice(cursor, ref.start))
      html += `<mark class="canvas__mark">${this.escape(text.slice(ref.start, stop))}</mark>`
      cursor = stop
    })
    html += this.escape(text.slice(cursor))
    // A trailing newline collapses under pre-wrap; a marker keeps heights aligned.
    this.backdropTarget.innerHTML = html.endsWith("\n") ? `${html} ` : html
  }

  autogrow() {
    this.inputTarget.style.height = "auto"
    this.inputTarget.style.height = `${this.inputTarget.scrollHeight}px`
  }

  // --- Small helpers ---

  hidden(name, value) {
    const input = document.createElement("input")
    input.type = "hidden"
    input.name = name
    input.value = value
    return input
  }

  hideSuggestions() {
    this.suggestionsTarget.replaceChildren()
    this.active = -1
  }

  setActive(index) {
    this.active = index
    this.suggestionRows.forEach((row, i) => row.classList.toggle("sugg__row--active", i === index))
  }

  escape(text) {
    const div = document.createElement("div")
    div.textContent = text
    return div.innerHTML
  }

  get suggestionRows() {
    return Array.from(this.suggestionsTarget.querySelectorAll(".sugg__row"))
  }

  get suggestionsOpen() {
    return this.suggestionsTarget.childElementCount > 0
  }
}
