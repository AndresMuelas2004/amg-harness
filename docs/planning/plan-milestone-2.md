# Implementation plan — Milestone 2 (Meal diary: Foods + progressive logging)

> Execution plan for the meal-diary milestone. One phase per slice; each ships
> with green CI (`bin/rails test && bin/rubocop && bin/brakeman -q`) before the
> next. Derived from `docs/requirements-v1.md` (US-06…US-11) and
> `docs/design-system.md`. **Read those before each phase.**
>
> **Status:** approved to execute · **Date:** 2026-07-06

## The scoping insight

Per requirements **rule 2** and **US-10**, v1 shows **no on-screen totals** and
computes **no macros**: summing calories is the *agent's* job (Milestone 4), not
the diary's. So **Milestone 2 computes nothing** — it stores data faithfully
(CRUD + plain lists) so the agent can compute later. The only real logic here is
capturing a food's nutritional snapshot onto a logged item.

## Decisions closed in discussion (2026-07-06)

- **Nutritional reference = `serving_kind`.** Each food declares how its values
  are expressed: `weight` (per 100 g), `volume` (per 100 ml), or `unit` (per 1
  unit). Covers weight foods (salmon) and countable foods (a yogurt pot) without
  forcing grams. **Optional (nullable, no default):** a food can be just a name;
  a new form pre-selects no pill, and the index shows the reference tag only when
  it is set. *(Closes the §5 "reference quantity" open decision.)*
- **`MealItem` is self-contained.** It always carries its own `name`, optional
  `quantity`/`unit`, and an optional nutritional snapshot. `food_id` is only a
  reuse/reference link. A free-text item is just a `name`; a linked item copies
  the food's name + values **at log time** (snapshot). *(Closes the §5
  "food deletion" open decision.)*
- **Food deletion = `dependent: :nullify`.** Deleting a food nulls the link on
  its items; the snapshot stays as an annotation. History is never broken
  (US-07).
- **Meal type = optional enum** on `MealEntry` (`breakfast`, `lunch`, `dinner`,
  `snack`, `other`). Groups a day and gives the agent context; never required.
- **No on-screen totals** (v1). Reaffirmed: the diary lists, the agent sums.
- **Photo via Active Storage, variants deferred.** `has_one_attached :photo` on
  Food. v1 renders the original (CSS-constrained), **no `image_processing`
  dependency** yet — thumbnails are a fast-follow if validation needs them.
- **Values are captured, not typed** (requirements rule 7). Calories, macros and
  `serving_kind` are meant to come from the **photo** (future extraction) and the
  **agent** (M4). M2 only stores them. So the manual forms are **photo-forward and
  progressive**: the primary path is minimal (a food = name + photo; an entry =
  title), and every nutritional field sits behind an "add details" disclosure —
  never a required wall of inputs. The photo is the richest input, not a
  decoration, so it is prominent in the food form.

## Meal flow — validated on the artifact (2026-07-06)

Closed after reviewing rendered screens (`docs/` artifact board). These shape
Phases 2–3; the **data model is unchanged** — only how it's entered/shown.

- **A meal is one living surface, not a form.** Create = view = edit are the same
  screen. You never "save first to then add items". Tapping *Registrar comida*
  opens the entry surface; you type the title and add items right there.
- **Autosave (Turbo).** Changes persist on their own (a quiet "Guardado"
  indicator); there is no submit button. **Lazy create:** the entry row is created
  on the first real input (title typed or first item added), so abandoning the
  screen leaves no orphan draft. If an item is added while the title is still
  empty, default the title from the `meal_type` label so the row stays valid
  (title presence is kept on the model). This is the one interaction subtlety to
  nail in Phase 2.
- **No date field.** `eaten_at`'s date is inherited from the day being viewed —
  *Registrar* is contextual to that day. There is a single, always-visible
  "Registrar comida" button (sticky), and **no top "+"**.
- **Time is not a field.** The day is **ordered by `meal_type`** (breakfast →
  lunch → snack → dinner → other; creation order breaks ties), not by clock. The
  day list shows the type as the marker, no clock. `eaten_at`'s time is auto-set
  (a sensible default per `meal_type`) and editable via an optional chip — stored
  for the agent, never required from the user.
- **Description = inline note.** A quiet, always-visible one-line note on the
  entry surface (not a disclosure), optional.
- **Edit in place, low friction.** Title editable inline; quantity tappable; each
  item removable via a discreet "×"; "Añadir alimento" inline. Deleting the whole
  meal is a sober text link at the bottom (rare action, low prominence) — no big
  Edit button, no separate edit form.
- **Cost:** the single surface uses Turbo Frames/Streams + a small Stimulus
  autosave controller — more JS than the rest of the app, but justified and still
  CLAUDE.md-compliant (controllers thin, logic in operations).

## Domain model (final for v1)

```
Food                         MealEntry                    MealItem
  user_id      belongs_to      user_id     belongs_to       meal_entry_id belongs_to
  name         string,req      title       string,req       name          string,req
  serving_kind enum,opt        eaten_at    datetime,req     quantity      decimal,opt
    (weight/volume/unit)       description text,opt         unit          enum(g/ml/unit),opt
  calories     decimal,opt     meal_type   enum,opt         food_id       fk,opt (nullify)
  protein_g    decimal,opt     timestamps                   calories      decimal,opt (snapshot)
  carbs_g      decimal,opt                                  protein_g     decimal,opt (snapshot)
  fat_g        decimal,opt                                  carbs_g       decimal,opt (snapshot)
  photo        Active Storage                               fat_g         decimal,opt (snapshot)
  timestamps                                                timestamps
```

Relationships: `User 1–N Food`, `User 1–N MealEntry`, `MealEntry 1–N MealItem`,
`MealItem 0–1 Food`. Ownership always via `Current.user`; a user only ever sees
and mutates their own rows (per-user isolation, rule 3). No `user_id` on
`MealItem` — it inherits ownership through its entry.

**Enums** are stored as strings (readable in the DB and for the agent), not
integers. `serving_kind` and `meal_type` labels come from `t()`; the stored
value is the English key.

**Decimals:** `calories` and macros as `decimal(7,2)` (grams/kcal with two
places is plenty; never rounded lossily). All nullable — "values only when
there's data" (rule 2).

---

## Phase 1 — Foods (Alimentos catalog)

**Goal:** a user manages their private food catalog with an optional photo and
optional nutritional values. Self-contained and usable on its own. *(US-06,
US-07.)*

**Changes**
- `bin/rails active_storage:install` + migration (creates AS tables). No
  `image_processing` gem; original image only.
- Migration: `foods` (`user_id` FK + index, `name` null:false, `serving_kind`
  **nullable, no default**, `calories`/`protein_g`/`carbs_g`/`fat_g`
  `decimal(7,2)` nullable, timestamps).
- `Food` model: `belongs_to :user`; `has_one_attached :photo`;
  `has_many :meal_items, dependent: :nullify` (added in Phase 3 with the table);
  `validates :name, presence: true`; `enum :serving_kind,
  { weight:…, volume:…, unit:… }, validate: { allow_nil: true }` (optional);
  numeric validations (`>= 0`, `allow_nil`) on values.
- `User has_many :foods, dependent: :destroy`.
- `FoodsController` — replace the stub with full CRUD
  (`index`/`new`/`create`/`edit`/`update`/`destroy`), scoped to
  `Current.user.foods`. Thin: plain CRUD is orchestration, no operation needed.
  Strong params; photo permitted.
- Views: `foods/index` (catalog cards — photo thumb *or* a camera placeholder,
  and the name only; neither the reference nor the values appear on the card,
  only inside a food; title + a "+" action live in the top app bar), `foods/new`,
  `foods/edit` (top app bar carries back + short title + Save, and Delete as a red
  trash on edit — Vía A, see design-system §4), a shared `_form` (photo-forward:
  live preview + red remove; name; the values behind an "Optional" disclosure —
  serving_kind segmented with nothing preselected + four value fields).
- `cards.css` (new) — `.card`, `.list-row`, `.tag` per design-system §6.
- Locale keys `en`/`es`: section title, field labels, serving_kind labels,
  empty state, create/update/delete flashes, validation copy.

**Tests**
- Model: valid with name only; name required; `serving_kind` inclusion; negative
  value rejected; deleting a food nullifies its items' `food_id` (guarded once
  items exist — assert in Phase 3, or with a fixture item here).
- Integration: index shows only my foods, not another user's; create with valid
  data (incl. photo) adds a food and redirects; invalid create re-renders with
  translated errors and adds nothing; update persists; destroy removes it.
  Assert `I18n.t(...)`.

**Done:** US-06 + US-07 satisfied; CI green.

---

## Phase 2 — Day view + the living entry surface (Diario)

**Goal:** browse the diary by day (ordered by `meal_type`) and log/edit a meal on
a single autosaving surface — no separate create/edit forms, no date/time typing.
*(US-08, US-10, US-11 for entries.)*

**Changes**
- Migration: `meal_entries` (`user_id` FK + index, `title` null:false,
  `eaten_at` datetime null:false, `description` text nullable, `meal_type`
  string nullable, timestamps; index on `(user_id, eaten_at)` for day queries).
- `MealEntry` model: `belongs_to :user`; `has_many :meal_items, dependent:
  :destroy`; `validates :title, :eaten_at, presence: true`;
  `enum :meal_type, %w[breakfast lunch dinner snack other], prefix: true`
  (optional → allow_nil); `scope :for_day`; an ordering scope by `meal_type`
  canonical order then `created_at` (a stored int rank or an ordered CASE).
- `User has_many :meal_entries, dependent: :destroy`.
- Routes: `resources :meal_entries`; `DiaryController#show` takes optional
  `?date=` (defaults to today in the user's zone), lists the day's entries in
  `meal_type` order with prev/next-day navigation.
- **Day view** (`diary/show`): day switcher + entries led by their `meal_type`
  tag (**no clock**) or an empty message. A **quick-add** form on the day (a
  `form_with` posting to `meal_entries#create`: title field + optional `meal_type`
  chips + hidden date) creates the entry right there — no separate `new` screen,
  no top "+". `create` redirects back to the day; a blank title returns with an
  alert.
- **Entry surface** — `meal_entries#show` renders the `_form` (view = edit): the
  title, `meal_type` chips, foods and a note. Save / Delete / back live in the
  **Vía A app bar** (Save is a form-associated button). `eaten_at` date from the
  viewed day, time auto-derived from `meal_type` (no manual time field in v1).
  Item UI (add/list) lands in Phase 3.
  - Form-based Save (works without JS); autosave stays a possible later
    enhancement.
- No totals anywhere on screen (reaffirm rule 2 in the view comments).
- Locale keys `en`/`es`: day header, meal_type labels, entry fields, note
  placeholder, empty state, autosave/flashes.

**Tests**
- Model: valid with title + eaten_at; each required; `meal_type` inclusion when
  present; `for_day` returns only that day's entries; ordering is by `meal_type`
  rank then creation.
- Integration: signed-in user sees only their day's entries; creating an entry
  from a given day inherits that date; lazy-create + autosave persists title /
  meal_type / note; empty (no title, no items) leaves nothing; edit and delete
  persist; another user's entry is not reachable (404/scoped). Assert
  `I18n.t(...)`.

**Done:** US-08 + US-10 + US-11 (entries) satisfied; CI green.

---

## Phase 3 — Enrich entries with items (free text + catalog link)

**Goal:** add detail to an entry — free-form description already exists; now
per-food items, free text by default, optionally linked to a catalog food which
snapshots its values. *(US-09, US-11 for items.)*

**Changes**
- Migration: `meal_items` (`meal_entry_id` FK + index null:false, `name`
  null:false, `quantity` `decimal(8,2)` nullable, `unit` string nullable,
  `food_id` FK nullable + index, `calories`/`protein_g`/`carbs_g`/`fat_g`
  `decimal(7,2)` nullable, timestamps).
- `MealItem` model: `belongs_to :meal_entry`; `belongs_to :food, optional: true`;
  `validates :name, presence: true`; `enum :unit, %w[g ml unit], allow_nil`;
  numeric validations; a `food_owned_by_entry_user` validation (a food_id from the
  form must belong to the entry's user).
- **Snapshot on a model callback** (`before_validation … on: :create`): when
  linked to a food, copy its `name` (if blank) + values, and default `unit` from
  the food's `serving_kind`. Free-text items keep just their name. *(Built as a
  callback rather than a `Callable` operation — it's the model's own derivation
  and composes with nested attributes; extract to an operation if it grows.)*
- **Nested attributes, single submit** (not per-item Turbo): `MealEntry
  accepts_nested_attributes_for :meal_items, allow_destroy: true,
  reject_if: blank`. The controller permits `meal_items_attributes:
  %i[id name food_id _destroy]`. One Save creates entry + items → returns to the
  day. **No manual quantity in v1** (the column stays for photo/agent).
- Views: the foods are a wrapping list of removable **chips** (`_item` carries the
  nested hidden fields; catalog-linked chips tinted). The add-food input
  (`meal_items_controller`, catalog passed as a JSON value) is **free-text
  first**: you type a name; after a few letters (`threshold`, default 3) matching
  catalog foods surface as suggestions (tap to link → snapshot), Enter adds free
  text, and it closes after each add. No prominent search, no explicit "free text"
  row. The description is a plain note field last (order: title · type · foods ·
  note). The input is progressive enhancement (JS untested; the server is tested
  via direct nested params).
- **Deferred (fast-follow):** "save «X» to my catalog" from the add-food input
  (create a name-only `Food` + link); autosave; per-item quantity/unit UI.
- `Food` deletion nullifies `food_id` without touching the item's snapshot
  (asserted now that items exist).
- Locale keys `en`/`es`: item fields, unit labels, "linked to catalog" tag, add
  from catalog vs free text, flashes.

**Tests**
- Operation: free-text item → built with name, no values; food-linked item →
  name + values copied from the food, unit defaulted from `serving_kind`; linking
  a food that has no values → item has no values (partial, nothing invented);
  quantity persists. No HTTP, plain args.
- Model: `name` required; `unit` inclusion when present; food deletion nullifies
  `food_id` and keeps the snapshot.
- Integration: add a free-text item to an entry; add a catalog-linked item and
  see it snapshotted; edit an item; delete an item; items on another user's entry
  are not reachable. Assert `I18n.t(...)`.

**Done:** US-09 + US-11 (items) satisfied; the meal diary is fully usable on
screen; CI green.

---

## Execution protocol

- Build **one phase at a time**; show it and get a nod before the next.
- Every phase ends with `bin/rails test && bin/rubocop && bin/brakeman -q` green.
- If a decision changes mid-flight, update `requirements-v1.md` /
  `design-system.md` **first**, then this plan, then the code.
- Before Phase 1, the closed §5 decisions above are reflected in
  `requirements-v1.md` §5 (done alongside this plan) and the Diario/Alimentos
  screens are added to `design-system.md` §8 once the artifacts are validated.
