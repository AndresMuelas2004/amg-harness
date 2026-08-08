# Implementation plan — Manual features refactor

> Work plan for the "manual features" round: reshape and extend everything the
> user operates **by hand**, so each operation is clean, well-encapsulated and
> trivial to later expose as an agent tool. Derived from a discovery conversation
> (decisions below) and constrained by `docs/requirements-v1.md`,
> `docs/architecture.md` and `docs/views.md`. **Read those before each phase.**
>
> **Status:** approved to execute · **Date:** 2026-07-13 ·
> **Branch:** `manual-features-refactor` → PR to `master`.

## Scope & guiding principles

- **Manual features only. The chat/AI is entirely out of scope** — do not touch
  it (models `chat`/`message`/`model`/`tool_call`, `app/models/llm/**`,
  `agent_controller`, `messages_controller`, `llm/chat_stream_job`, the `agent`/
  `messages` views, the `composer`/`auto_scroll` Stimulus controllers, the
  `ruby_llm` initializer, the `chats`/`messages`/`models`/`tool_calls` tables, and
  `test/amg/**`). It already lives on `master`; leave it alone.
- **AI-ready by design.** Everything the user stores here (foods, tastes,
  allergens, habits, personal data) is future material the agent will read, and
  every manual operation will later be wrapped as a tool. Model storage cleanly so
  it is easy for the agent to consume; encapsulate operations
  (`app/models/<model>/<operation>.rb`, `extend Callable`) so exposing them as
  tools is trivial. **Build no tool/chat code now.**
- **Mobile-first, hard.** The app is used ~99% on mobile. On mobile there is **no
  sidebar** (it is `display:none` < 900px): navigation is the **Home hub** + the
  section **topbar** (back chevron + contextual actions). Every placement decision
  targets mobile; the desktop sidebar only mirrors it.
- **Repo conventions, no exceptions** (`CLAUDE.md`): controllers only orchestrate;
  logic in models/operations; ownership always via `Current.user`; `t()` for every
  user-facing string in `es` + `en` (default `es`, snake_case keys, double quotes,
  i18n-tasks green); plain CSS tokens-first (`docs/views.md`); everything ships
  with model/operation + controller integration tests; never system/browser tests.
- **Renames are labels-only.** Section renames change **only** i18n labels; routes
  and controllers keep their current English names (`diary`, `foods`, `profiles`).
  New sections get new English controllers (`settings`, `trainings`).

## Closed decisions (discovery, 2026-07-13)

### 1 · Settings (new "Ajustes" section)

- New account/app section. Entry point: a **gear ⚙ at the top of the Home hub**
  (mirrored as a sidebar item on desktop). It is *account/meta*, kept off the
  content cards.
- Contains: **language** (moved here out of Profile — global app switch),
  **sign out** (centralised here; the sidebar keeps its quick sign-out on desktop),
  **change password** (screen shown only when the account has a password — hidden
  for Google-only accounts), **delete account**, and an **About / version** footer.
- **Language lives only in Settings** (removed from Profile).
- **Delete account = strong confirmation:** a danger zone requiring the user to
  retype their email (or an explicit checkbox) before deleting. Operation
  `Account::Delete` (`extend Callable`); cascade delete is already covered by
  `User has_many … dependent: :destroy` (foods, meal_entries, sessions,
  identities, chats + their Active Storage blobs). Then sign out and redirect to
  registration.

### 2 · Personal data (Profile)

- Profile keeps **body data only** (`name`, `sex`, `date_of_birth`, `height_cm`,
  `weight_kg`). `goal` stays chosen on Home; `language` is now in Settings.
- **Allergies/intolerances and health conditions move to the food section**, held
  in `DietaryProfile` (below), because they are eating constraints, not body data,
  and the agent reads them alongside tastes.
- Profile label unified to **"Datos personales"** everywhere (nav + card).

### 3 · Food preferences (rename of "Alimentos")

- Renamed to **"Preferencias alimenticias"** (label only).
- The section screen = a compact **"Gustos y restricciones" card at top** (taps
  into its own edit screen) **+ the food catalog below** (cards + `+`). Keeps the
  frequent action (browse/add foods) front and centre on mobile.
- Two distinct things confirmed (beats the old "two lists" idea): a **catalog of
  concrete foods** (structured nutrition, referenced by meals & the agent) and a
  **free-text taste description** (natural language).
- **Tastes = a single free-text field** (`taste_notes`) with a guiding
  placeholder. The agent extracts likes/dislikes from prose.
- **DietaryProfile** — dedicated 1-1 model with `User` holding the whole eating
  profile (tastes + allergens + health notes) as one AI-readable object; keeps the
  `users` table clean and scales.
- **Allergens = tappable chips of the 14 standard allergens + free-text "otros".**
  Health conditions = an optional free-text field.
- **Food gains** `brand` (string, opt) and `description` (text, opt, 1–2 lines),
  filled in the same progressive form. **Nutrients expand to the full standard
  label**: energy + fat (of which saturates) + carbs (of which sugars) + fibre +
  protein + salt — all optional, behind the disclosure.
- **Photos → `has_many_attached :photos`** (first = card image; all = sources for
  future extraction). **OCR wiring, inert:** build 1–2 photo capture + store the
  photos + a real seam operation `Food::ExtractFromPhotos` that does nothing yet;
  fields stay manual; soften the current copy that promises "de la foto sacamos sus
  valores por ti" so it doesn't over-promise while inert.

### 4 · My meals (rename of "Diario")

- Renamed to **"Mis comidas"** (label only); kept **separate** from Preferences.
- Keeps per-type logging (breakfast/lunch/snack/dinner), day navigation, and the
  meal as **free text**.
- **Calendar view (new):** the section opens on the day (logging); a **calendar
  icon in the topbar** opens a multi-day view to jump to any day. Visualisation &
  quick navigation only — no complex calendar features.
- **Inline references (new) replace the chips:** the meal becomes a single
  free-text field where words matching the catalog can be linked (turn blue) via a
  suggestions dropdown (from the 3rd letter). Each link **reuses `meal_items`**
  (with its value snapshot) and stores the text span it covers. The chip picker is
  removed. (Live highlighting needs a `contenteditable`/overlay — a Phase-5 detail.)

### 5 · Training (new "Entrenamiento" section)

- Nutrition context, not exercise: **no** sets, muscle groups, or type dropdowns.
- **Hybrid model:** a general free-text field (simple level) **+** an optional list
  of **blocks** (detailed level). `TrainingProfile` (1-1 with `User`) holds
  `notes` + `has_many :training_blocks`.
- **Block:** `name` + `description` (free), **day(s) of week as a selector**
  (optional), and `schedule` + `frequency` as free text — all optional.
- Label: **"Entrenamiento"** (short), with a clarifying subtitle.

## Resulting data model (additions only)

```
DietaryProfile (new, 1-1 User)     Food (existing, add)          MealItem (existing, add)
  user_id       belongs_to           brand         string,opt      text_start   integer,opt
  taste_notes   text,opt             description   text,opt        text_length  integer,opt
  allergens     string[],default []  saturated_fat_g decimal,opt   (position of an inline
  allergens_other text,opt           sugars_g      decimal,opt      reference in the meal text)
  health_notes  text,opt             fiber_g       decimal,opt
                                     salt_g        decimal,opt
TrainingProfile (new, 1-1 User)      photos        has_many_attached (was has_one :photo)
  user_id       belongs_to
  notes         text,opt           TrainingBlock (new)
                                     training_profile_id belongs_to
                                     name        string,opt
                                     description text,opt
                                     days        string[],default []   (mon..sun)
                                     schedule    string,opt
                                     frequency   string,opt
```

- `User has_one :dietary_profile`, `has_one :training_profile` (both
  `dependent: :destroy`). Ownership stays via `Current.user`.
- Allergen keys (English, stored): `gluten, crustaceans, eggs, fish, peanuts,
  soybeans, milk, nuts, celery, mustard, sesame, sulphites, lupin, molluscs`
  (labels via `t()`), validated by inclusion.
- Migrating `photo` → `photos`: update existing Active Storage attachment rows
  (`name: "photo"` → `"photos"` for `record_type: "Food"`). Trivial with dev data.
- Enums/arrays stored as strings (readable for the agent), per architecture.md.
- New operations: `Account::Delete`, `Food::ExtractFromPhotos` (inert seam),
  password change (thin controller or `Password::Update` if it grows).

## Navigation map (after the round)

Home hub (mobile), top → bottom: **⚙ Settings** (gear, top-right) · greeting ·
Goal selector · **Mis comidas** · **Preferencias alimenticias** · **Entrenamiento**
· **Datos personales** · **Teoría** · **Agente** (dark card, docked). The desktop
sidebar mirrors this set. Order by usage frequency; fine-tuned during design.
New icons needed in `shell/_icon`: `settings` (gear), `training` (dumbbell),
`calendar`. (No gear/dumbbell/calendar icon exists today.)

## Roadmap (phases — each shippable, CI green before the next)

Every phase is implementation with a deliberate **mobile-first visual design** pass
(use `frontend-design` / `web-design-guidelines` + `docs/views.md` tokens and
components; reuse before adding). All product decisions are closed, so phases are
autonomous; the user reviews the rendered screens per phase.

- ✅ **Phase 1 — Settings & account.** New `settings` section + gear entry on Home
  (+ sidebar) + `calendar`/`settings`/`training` icons as needed; move language
  out of Profile; centralise sign-out; change-password screen (password accounts
  only); delete-account (strong confirm + `Account::Delete` + cascade + logout);
  About/version footer; Profile relabeled "Datos personales". Tests: `Account::Delete`
  operation; integration for settings, password change, account deletion.
- ✅ **Phase 2 — Preferences section + DietaryProfile.** Rename Alimentos →
  Preferencias alimenticias (labels); section screen = "Gustos y restricciones"
  card + catalog list; `DietaryProfile` model + migration (tastes, allergens[],
  allergens_other, health_notes); edit screen (taste textarea + allergen chips +
  otros + health notes). Tests: model + integration.
- ✅ **Phase 3 — Enriched food catalog + inert OCR.** Food `brand`, `description`,
  expanded nutrients (migration); `photos` `has_many_attached` (+ attachment data
  migration) and multi-photo capture UI; `Food::ExtractFromPhotos` inert seam;
  soften photo copy; updated food form (progressive). Tests: model fields, inert
  operation, integration for foods CRUD incl. photos.
- ✅ **Phase 4 — My meals: rename + calendar.** Rename Diario → Mis comidas
  (labels: `nav.diary`, `home.cards.diary`, `diary.show.title`); read-only month
  calendar (`diary#calendar` at `/diary/calendar`, `?month=YYYY-MM` navigation)
  reached from a `calendar` topbar icon on the day view; it marks days with entries,
  highlights today, and links each day to its `diary_path(date:)`. The
  days-with-entries logic is `MealEntry.days_with_entries(month)` (scoped via
  `Current.user`), not the controller. Tests: model scope + integration for calendar
  render, marking, month navigation, ownership, and day jumps.
- ✅ **Phase 5 — My meals: inline references.** Replaced the chip picker with inline
  linked words (native `<textarea>` over a highlight backdrop — see docs/views.md);
  `MealItem` `text_start`/`text_length` (migration); rewrote `meal_items_controller`
  for inline autocomplete + full-name replacement + snapshot + position; server-side
  read-mode highlighting (`highlighted_title` helper, `.ref` spans in the diary list).
  Tests: model position field; integration creating/editing an inline reference via
  nested params + the day list rendering the highlight.
- ✅ **Phase 6 — Training.** `TrainingProfile` (1-1 User, `notes`) + `TrainingBlock`
  (`has_many`, `days` string[] mon..sun, inclusion-validated + normalized) with
  migrations; new "Entrenamiento" section = `training_profiles#edit`/`update`
  (free-text `notes` + an optional, dynamic list of blocks:
  name/description/day chips/schedule/frequency) with a `nested-form` Stimulus
  controller that clones a `<template>` to add blocks and marks `_destroy` to
  remove them; Home hub card + sidebar entry (after Preferences) + a `training`
  (barbell) icon. Tests: models (validations, day normalization, nested
  `reject_if`, cascade destroy) + integration (lazy build, create with a block,
  nested `_destroy`, ownership, auth).
- ✅ **Phase 7 (optional) — Navigation & visual polish.** Final cross-section pass,
  presentation only (no models/routes/controllers/behaviour). Reordered the Home hub
  cards by usage frequency (Mis comidas · Preferencias · Entrenamiento · Datos
  personales · Teoría, per the navigation map) and aligned the desktop sidebar's
  content order to match. Reshaped the `training` (barbell) icon so it fills the
  icon box like its siblings (it read too small next to `apple`/`profile`); the
  other new icons (`settings`, `heart`, `calendar`) already share the viewBox and
  stroke. Gave the Training landing its topbar title ("Entrenamiento"), matching
  Datos personales and the other section landings. Browser-reviewed every screen at
  a ~390px mobile viewport; empty states and long-`es` text checked (no overflow).
  The reusable components (multi-select chips, inline reference editor, month
  calendar, multi-photo field, nested-form blocks) were already documented in
  `docs/views.md` by Phases 2–6, so no doc debt remained.

## Round 2 — manual-use refinements (2026-07-14)

A second discovery pass on the shipped manual features (decisions closed with the
user on 2026-07-14). Same guardrails as round 1: **no chat/AI code of any kind**,
mobile-first, repo conventions, CI green per phase. The AI/OCR stays out of scope —
the inert `Food::ExtractFromPhotos` seam is left untouched.

### Closed decisions

- **Home order (mobile).** Reorder the hub link-cards to: Objetivo · Teoría · Datos
  personales · Preferencias alimenticias · Mis comidas · Entrenamiento · Agente (the
  goal disclosure stays on top, the agent card stays docked at the bottom). The
  desktop sidebar mirrors the same content order. (Supersedes the round-1
  navigation-map order.)
- **Allergen chips — curated defaults + disclosure.** The 14 EU allergens are kept
  and all stay valid, but only the **8 most common/recognisable** show by default
  (researched, SEAIC/EAACI): `milk`, `gluten`, `eggs`, `nuts`, `peanuts`, `fish`,
  `crustaceans`, `soybeans`. The other six (`celery`, `mustard`, `sesame`,
  `sulphites`, `lupin`, `molluscs`) move behind a **"Ver más alérgenos"** native
  `<details>` disclosure (still structured chips, still English keys); the free-text
  `allergens_other` field stays. Surgical: **labels unchanged**, only the
  default/expanded split is new (+ the disclosure opens if a hidden allergen is
  already selected). No model data or validation change.
- **Meal inline references — keep the typed word.** When a suggestion is picked, the
  word the user typed **stays as written** and is only highlighted + linked (was:
  replaced by the catalog's canonical name). The reference still records `food_id` +
  the covered span; the visible text is the user's own word. The linked highlight
  (and its reference chip) turn **blue** (was the brand-green tint), per the user's
  description. Quantity ("medio plato") stays as free text — only the food word links.
- **Training blocks — per-block persistence.** Each block is saved on its own (Turbo),
  not via the single global submit. A **saved** block renders as a distinct-colour
  card (darker/tinted) with an **Edit** action and a **red** delete; a **draft** block
  (just added, not yet saved) renders plain white and is ephemeral — navigating away
  drops it (it was never persisted). Mirrors how the food catalog already treats
  records; a saved block feeds the agent's context immediately.

### Roadmap (round 2 — same execution protocol as round 1: visible interactive session, `/navegador-cdp` amuelas30 ~390px, chained automatically, CI green per phase)

- ✅ **R2·1 — Home order + allergen chips.** Reordered the Home hub link-cards
  (Teoría · Datos personales · Preferencias alimenticias · Mis comidas · Entrenamiento,
  with the goal disclosure on top and the agent still docked) and aligned the desktop
  sidebar's content order (`nav_sections`) to match. Split the allergen chips into
  `DietaryProfile::DEFAULT_ALLERGENS` (the 8 shown up front) and `MORE_ALLERGENS` (the
  other six) behind a native "Ver más alérgenos" `<details>`, reusing the existing
  `.disclosure` component; the disclosure renders open when one of the hidden six is
  already selected, and `allergens_other` plus the hidden empty param are untouched.
  Display-only: `ALLERGENS` and its validation are unchanged. Tests: hub card order,
  the chip split, the auto-open, and a guard that the two constants partition
  `ALLERGENS`. Two atomic commits.
- ✅ **R2·2 — Meal references: keep word + blue.** Picking a suggestion now leaves the
  word exactly as typed and only links it: `pickFood` stops rewriting the textarea and
  records the span of the user's own word, modelling the pick as a zero-delta edit so a
  word that was already linked is cleanly re-linked (no duplicate or overlapping spans).
  The food's catalog name still travels with the reference, so the pill and the item's
  snapshot are unchanged — `_reference`, `highlighted_title` and `MealItem` needed no
  change (the helper already spans `title[start...stop]`). Recoloured the highlight
  (`.canvas__mark`), the reference pill (`.ref-tag`) and the read-view span (`.ref`) to
  blue via two new tokens, `--color-reference` / `--color-reference-tint`, keeping links
  visually distinct from the brand accent. Tests: the inline-reference integration now
  uses a word that differs from its catalog name, so it tells "keep" from "replace".
  Browser-verified at ~390px (editor, save, day list). Two atomic commits.
- ✅ **R2·3 — Training: per-block save.** Replaced the single-submit nested form with a
  RESTful `training_blocks` controller (`new`/`create`/`edit`/`update`/`destroy`), flat
  routes (the owner comes from `Current.user`, so no parent id in the path) and
  ownership scoped through a new `User has_many :training_blocks, through:
  :training_profile`. Each block is its own `turbo_frame_tag`, so `edit` swaps a card
  for its form in place and `update` streams the card back; `create` appends into
  `#training_blocks` and empties the `#new_training_block` draft slot; `destroy`
  removes the frame — every action with an HTML redirect fallback for JS off, so
  `nested_form_controller.js` was deleted rather than repurposed (the component now
  needs no JS of ours). The profile is *built*, not created, when the first block
  saves: `belongs_to` autosave stores it only once the block validates, so a rejected
  block leaves no empty profile behind. `TrainingBlock` gained `validates :name,
  presence: true` (+ name normalization) — what the old form's `reject_if` used to
  prevent — and `accepts_nested_attributes_for` is gone, leaving
  `training_profiles#update` to handle `notes` only (with a hint on the screen saying
  so). Saved cards are accent-tinted with Edit + a red trash; drafts stay white and
  ephemeral. Day labels moved to `training_blocks.days`/`day_names` with the views that
  use them. Tests: blocks controller integration (create incl. lazy profile + turbo
  stream, invalid create, update, destroy, ownership ×3, auth), the name validation,
  and the profile tests rewritten for the notes-only update. Browser-verified at ~390px.
- ✅ **R2·4 — Meal references: fixes after review.** Two issues the user hit once R2·2
  shipped. (1) **Pick now substitutes** — picking a suggestion replaces the typed word
  with the catalog food's full name (blue), reversing R2·2's "keep the typed word" after
  the user saw it live and asked for substitution. (2) **The diary quick-add gains the
  editor** — it was a plain `<input>` (so the browser's own autocomplete showed and no
  catalog dropdown/linking worked); the `.canvas` editor was extracted to
  `meal_entries/_title_editor` and is now shared by the entry surface and the quick-add
  (`diary#show` builds `@new_entry`; `create` already permitted `meal_items_attributes`).
  Also fixed a latent glitch: destroyed reference pills rendered as empty chips because
  `.ref-tag`'s own display overrode the `[hidden]` attribute (`.ref-tag[hidden] { display:
  none }`). Tests: the inline-reference integration reverted to the substitute span + a
  quick-add-with-reference case; the diary quick-add test asserts the canvas textarea.
  Browser-verified both screens at ~390px (catalog dropdown + blue substitution). Three
  atomic commits.
- ✅ **R2·5 — Training summary auto-saves.** The screen had two saves (the top-bar
  `Guardar` for the notes summary + the per-block saves), which read as redundant. The
  summary now auto-saves as you type (debounced) and on blur via a new Stimulus
  `autosave` controller — it submits over Turbo, `training_profiles#update` answers
  `head :no_content` (no navigation), and a brief "Guardado ✓" confirms. The top-bar
  `Guardar` is gone; a fallback submit stays hidden for JS off (a normal redirect).
  Tests: a turbo-stream update returns 204 and persists (the html redirect path is
  unchanged). Browser-verified at ~390px. One commit.

## Execution protocol

- Phases run one at a time in a **clean session**, orchestrated by the /pipeline
  driver. **Phase 1** ran headless; **Phases 2 → end** run in a **visible
  interactive terminal** (autonomous permissions) so the user can watch, and are
  **chained automatically without pausing for approval** (user-authorised
  2026-07-13) — the orchestrator only stops if a phase fails, hits an unforeseen
  decision, or conflicts with a rule.
- Each phase ends with `bin/rails test && bin/rubocop && bin/brakeman -q` green and
  CI's locale check (`i18n-tasks missing` + `unused`) green. On Windows the test
  run needs `PARALLEL_WORKERS=1` (no `fork()`).
- **Browser checks:** a phase that needs to verify a screen/flow uses the
  `/navegador-cdp` skill with the **amuelas30** account (Chrome on port 9222),
  emulating a ~390px mobile viewport.
- **Design:** mobile-first and above all **usable, efficient and intuitive**
  (visual polish is secondary right now). `frontend-design` /
  `web-design-guidelines` may be used at the implementer's discretion; always reuse
  `docs/views.md` tokens/components before adding new CSS.
- If a decision changes mid-flight, update this doc **first**, then the code.
- Update each phase's ⬜ → ✅ here as it lands; keep this the living record.

## Notes — preexisting debt (out of scope)

- **`agent.thinking` (chat/AI locale key).** Introduced in `chat v1` (already on
  `master`), currently unreferenced — the streaming "thinking" indicator renders
  animated dots, not this text. Per the "don't touch the chat" rule it was **not**
  edited or deleted; instead it is whitelisted in `config/i18n-tasks.yml`
  (`ignore_unused`) so CI's `unused` check passes. It still surfaces under
  `i18n-tasks health` normalization, which **CI does not run** (CI runs only
  `missing` + `unused`). The chat owners decide whether to use or drop it.
