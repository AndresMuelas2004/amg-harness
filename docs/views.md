# FitMeal — Building Views

> How we build screens here. The point of this file: when you add or change a
> view, **reuse what already exists** instead of reading every template or
> inventing new CSS. It is the inventory of tokens, stylesheets, and components to
> build on. Keep it current as the component set grows — but only real, reusable
> things; no changelog, no dead options.

## Principles

- **Plain CSS only.** No Tailwind, no framework.
- **Tokens first.** Never write a raw color/size/space in component CSS — use a
  token from `tokens.css`, or add one there. `tokens.css` is the source of truth
  for the numbers; this file explains what exists, not their values.
- **Reuse before you add.** Check the component inventory below first. A new
  screen should mostly be existing components arranged, plus minimal glue CSS.
- **Mobile-first**, enhanced for desktop at `min-width: 900px`.
- **Survives long Spanish text.** `es` runs ~20–30% longer than `en`; never fix a
  label's width so it clips.
- **Every string through `t()`** — see `docs/architecture.md`.

## Tokens (`tokens.css`)

CSS custom properties on `:root`. Families:

- **Color** — brand (`--color-accent`, `--color-accent-strong`, `--color-accent-tint`),
  grounds/ink (`--color-bg`, `--color-surface`, `--color-ink`, `--color-muted`,
  `--color-line`), semantic (`--color-danger[-tint]`, `--color-warn[-tint]`),
  inline references (`--color-reference[-tint]` — the blue a linked catalog food
  wears, kept apart from the brand accent), and the agent surface
  (`--color-agent-*`, `--gradient-agent`). Neutrals are biased green-grey, not
  pure grey.
- **Type** — `--font-ui` (Adwaita Sans, self-hosted) / `--font-mono`; a mobile
  scale (`--text-display|h|title|body|small|eyebrow`); weights, leading, tracking.
- **Space** — `--space-1..10` (4→64).
- **Radius** — `--radius-control|card|bubble|pill`.
- **Elevation** — `--shadow-raised|floating|agent`.
- **Controls** — `--control-input-h` (48), `--control-btn-h` (50), `--focus-ring`.
- **Motion** — `--motion-fast|base`, `--ease-out` (always guard with
  `prefers-reduced-motion`).

## Stylesheet map (`app/assets/stylesheets/`)

Every `.css` here is auto-included by `stylesheet_link_tag :app`; file order does
not matter (tokens are on `:root`).

| File | What's in it |
|---|---|
| `tokens.css` | The design tokens (above). |
| `base.css` | Reset, typography defaults, `.eyebrow`, `.text-muted`, font-face. |
| `buttons.css` | `.btn` and variants. |
| `forms.css` | Fields, errors, banners, segmented control, disclosure, photo field, language toggle. |
| `cards.css` | List container, food cards, tags, empty state. |
| `shell.css` | App frame: sidebar, top app bar, toasts, agent dock, agent composer/placeholder. |
| `home.css` | The Home hub (greeting, cards, goal selector). |
| `diary.css` | Diary day, quick-add, month calendar, the inline reference editor + read-view highlight. |
| `profile.css` | Profile identity header and fields. |
| `settings.css` | Settings — grouped account rows, danger zone. |
| `training.css` | Training — the block card (saved vs editable), its actions, the day chip strip. |
| `theory.css` | Approach index (`.theory-*`) and the long-form document (`.prose`: headings, lists, callout blockquotes, scrollable tables). |
| `auth.css` | Sign-in / sign-up split layout. |

## The app frame (`layouts/shell.html.erb`)

Signed-in pages render inside the shell: `sidebar` + `app-main`, where `app-main`
holds the top bar and the `app-content` column (which renders the flash, then your
page). Auth screens use `layouts/auth.html.erb` instead. Content is width-capped
and centered on desktop; the Home hub is narrower still.

### Top app bar — the navigation model

Every section except Home has a top bar, filled by the view through
`content_for` slots that `shell/_topbar.html.erb` renders. The bar shows nothing
when no slot is set (that's Home). Navigation is a **back chevron only** — up one
level (section → Home, detail → its section); there is no bottom bar.

- `content_for :page_title` — the title (index screens; detail forms omit it).
- `content_for :topbar_back, some_path` — renders the back chevron.
- `content_for :topbar_actions do ... end` — right-side actions.

**Index screen** = back to Home + title + a compact `+` action:

```erb
<% content_for :page_title, t(".title") %>
<% content_for :topbar_back, root_path %>
<% content_for :topbar_actions do %>
  <%= link_to new_food_path, class: "topbar__btn topbar__btn--add",
        aria: { label: t(".new") } do %>
    <%= render "shell/icon", name: "plus" %>
  <% end %>
<% end %>
```

**Detail / form screen** = back to the parent, no title, `Guardar` (+ a red
`topbar__btn--danger` trash on edit) in `:topbar_actions`. Forms carry no action
row of their own: the submit is a form-associated button (`form=`) living in the
bar, so it sits above and submits the form below (see `foods/new`/`edit` + the
stable form id in `foods/_form`). Exception: the Training summary auto-saves
(Stimulus `autosave`), so its screen carries no bar `Guardar` — see the component
below.

## Component inventory

Reach for these before writing new markup or CSS.

- **Buttons** (`.btn`): `--primary`, `--danger`, `--ghost`, `--google`; `--block`
  (full width), `--sm`.
- **Fields** (`forms.css`): wrap each control in `.field` with `.field__label` +
  `.field__control`; `.field__hint` for help, `.field--error` + `.field__error`
  for validation. `.field-grid` lays two-up (e.g. height/weight). `.divider`
  separates a form section (e.g. above the Google button).
- **Banners:** `.banner--error` / `.banner--notice` / `.banner--warn` for
  form-level messages (page-level flash is the toast system, rendered by
  `shell/_flash`).
- **Segmented control** (`.seg` + `.seg__pill`): one-tap choice for an enum —
  radios styled as pills, nothing preselected. Used for `serving_kind`. **Chips**
  (`.quick-add__types`, meal-type chips) do the same for shorter option sets.
- **Multi-select chips** (`.chips` wrap + `.chip-toggle` / `.chip-toggle__pill`):
  checkbox-backed toggle pills, each independently on/off — the many-choice
  counterpart of `.seg`. Used for the dietary allergens. Ship a hidden empty value
  (`hidden_field_tag "…[key][]", ""`) so deselecting all still submits the field.
- **Disclosure** (`.disclosure`): a `<details>` for optional/secondary fields
  (e.g. a food's nutritional values behind "Opcional").
- **Photo field** (`.photo-field`, Stimulus `photo-field`): multi-photo capture for
  a `has_many_attached` input — the primary control on the food form. Up to two
  photos (`data-photo-field-max-value`): an empty capture tile
  (`.photo-field__drop`), a thumbnail grid (`.photo-field__grid` / `__item`, each
  freshly-picked file with its own `.photo-field__remove`), and an "add / change"
  tile (`.photo-field__add`) to reopen the picker once photos exist. The `<template
  data-photo-field-target="icon">` feeds the JS-built remove buttons their trash
  icon. Progressive: the native `multiple` file input still works with JS off, and
  the controller drops blank entries so submitting on edit without re-picking keeps
  the stored photos.
- **Extraction result** (`#extraction_result`, partial `food_extractions/_result`):
  the photo field's "Procesar" reply — a status banner (`.banner--notice`/`--warn`/
  `--error`) plus an `.extraction__issues` list of what got in the way. Lives inside
  a stable `role="status"` region in `foods/_form` (never itself replaced, so
  assistive tech keeps announcing it) that Turbo Streams update in place. A
  no-photo or rate-limited reply never attempted a read, so it skips the list and
  banners the issue's own text instead of the generic "unreadable" headline.
- **Nutrition label** (`.nutrients` + `.nutrients__row`, `forms.css`): compact
  label-left / value-right rows for a food's nutrients, ordered like a real label;
  `--sub` indents an "of which…" child (saturates under fat, sugars under carbs).
  The value reuses `.field__control` (+ `.nutrients__control`). Rendered row-by-row
  by `foods/_nutrient_row`.
- **Lists:** `.stack` is the `<ul>` list container; render a collection partial
  into it (`<ul class="stack"><%= render @foods %></ul>`).
- **Cards & tags:** `.food__*` for the photo-forward food card; `.tag--ref` /
  `.tag--meal` for reference/meal-type tags; `.empty` + `.empty__icon` for empty
  states (icon + title + body + a primary action).
- **Inline reference editor** (`.canvas`, Stimulus `meal-items`, partial
  `meal_entries/_title_editor`): the meal's text (`title`) as a link-as-you-type
  field, **shared by the entry surface and the diary quick-add**. Technique — a
  native `<textarea>` (`.canvas__input`) laid over a highlight `.canvas__backdrop`;
  both share identical text metrics so `.canvas__mark` paints the reference tint
  exactly behind a linked word while the textarea carries the real (mobile-native)
  input. From the 3rd letter of the word at the caret, catalog matches surface in
  the floating `.sugg` dropdown; picking one **replaces the word with the food's full
  name**, marks it, and appends a reference (the pill shows — and the item snapshots —
  that name). Each reference is a linked `meal_item` (food_id +
  `text_start`/`text_length`) rendered by `meal_entries/_reference` as a `.ref-tag`
  unlink pill carrying its nested-attributes hidden fields; the JS owns the pills,
  rebuilding them (and the overlay) on every edit (an unlinked saved pill stays as a
  hidden `_destroy` tag — `.ref-tag[hidden]` keeps it out of view). Progressive: with
  JS off it's a plain textarea that still saves, and references are preserved (omitted
  nested records are never destroyed). Read view: `highlighted_title` wraps linked
  spans in `.ref` (coloured text) in the diary list.
- **Month calendar** (`diary.css`): a read-only month grid for jumping between
  days. `.cal-nav` (prev/next month + centered `.cal-nav__label`) sits above a
  7-column grid (`.cal__weekdays` header + `.cal__grid` of `.cal__day` cells,
  Monday-first). A day is a link to `diary_path(date:)`; `--logged` tints days that
  have entries, `--today` rings the current day, `--pad` fades the inert
  neighbouring-month days. Weekday/month names come from `l(date, format:)`
  (`date.formats.calendar_weekday` / `calendar_month`).
- **Hub (Home):** `.hub-card` (`--agent` dark sticky card, `--goal` for the goal
  selector), `.goal-opt` for the three always-open goal options.
- **Agent dock** (`.agent-dock` + `.agent-dock__btn`, partial `shell/_agent_dock`):
  the dark pill that puts the agent one tap from every screen, rendered by the
  shell layout itself — you never add it to a view. `agent_dock?` decides: every
  screen but Home (which carries the agent as its own card) and the agent's own.
  Sticky rather than fixed, so it inherits the content column's width and desktop
  centering; `margin-top: auto` floats it to the bottom of a short screen, and a
  long one scrolls beneath it. The strip is `pointer-events: none` so only the pill
  swallows clicks — the content passing behind it stays live.
- **Settings list:** `.settings-card` groups `.settings-row`s (a form, link or
  button, always full width, divided by a bottom border) — a link row ends in a
  `.settings-row__chev`; `.settings-row--lang` stacks a label over its control for
  a row with its own inline submit. `.settings-card--danger` for a danger zone.
- **Self-saving block cards** (`.training-blocks` / `.block-list` / `.block-card`,
  Turbo Frames — no JS of our own): a list whose records each save on their own,
  independently of the screen's main form (training blocks). Colour carries the
  state, which is the whole point of the component: a **saved** block is a
  `.block-card--saved` read card, accent-tinted so "this is in the database" is
  visible at a glance, closed by `Editar` + a red `.block-card__delete` trash
  (`turbo_confirm`). An **editable** block — a fresh draft or a saved one being
  edited — is the plain white `.block-card` form, closed by a
  `.block-card__actions` row (discard left, save right). Each card is its own
  `turbo_frame_tag record`, so `edit` swaps a card for its form in place and
  `update` streams the card back; `create` appends into `#training_blocks` and
  empties the `#new_training_block` draft slot (which `:empty` collapses so it
  costs no gap), and `destroy` removes the frame. A draft is never persisted, so
  leaving the screen simply drops it — and "Descartar" is just a link navigating
  the frame back to the screen (an empty slot, or the untouched saved card).
  Progressive: with JS off every action falls back to a full page + redirect. Day
  choice reuses the multi-select chips as a compact strip (`.chips--days`).
- **Auto-save field** (Stimulus `autosave`): a single-field form that saves itself
  as you type (debounced) and on blur — no manual button. It submits over Turbo, so
  `update` answers `head :no_content` and the page never navigates; a brief
  "Guardado ✓" (`.autosave` row / `.autosave__status`) confirms on
  `turbo:submit-end`. A fallback submit is hidden on connect, so with JS off it stays
  and the field is still saveable via a normal redirect. Used for the Training summary.
- **Icons:** `<%= render "shell/icon", name: "plus" %>` (also `back`, `trash`,
  `camera`, `chevron_down`, `calendar`, `training`, …) — inline SVG, one partial.
- **Toasts:** `.toast*` (Stimulus `toast`) — auto-dismissing flash, rendered from
  the controller's `notice:` / `alert:`.

## Adding a new screen — checklist

1. Does a component above already cover it? Use it; don't fork markup or CSS.
2. Wire the top bar via the `content_for` slots (index vs detail pattern above).
3. Tokens, never raw values. New shared value → add a token.
4. All strings through `t()`, both locales, lazy keys.
5. Check it with the longer `es` text; nothing should clip or overflow.
