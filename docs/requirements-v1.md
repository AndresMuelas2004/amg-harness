# FitMeal — v1 Requirements

> Product source of truth. This is the reference that guides all development
> until the first version is complete. It stays alive: when a decision changes,
> it is updated here before the code.
>
> **Status:** initial draft · **Date:** 2026-07-05

---

## 1. Vision

FitMeal is an app for people who want to **improve their nutrition with a
concrete goal** (eat balanced, bulk, or cut). It provides a **closed theory
layer** —three approaches written by us— and a flexible **meal diary**, all
operable through a **conversational agent** (voice and chat) that is the app's
differentiating piece.

**Who it's for:** a specific niche of people with a clear nutritional goal who
want to log what they eat without the friction of traditional macro-tracking apps.

**What it is NOT:**

- Not a future meal planner and it does not generate diets automatically.
- It does not run a goal engine: no numeric-target dashboard nor a prescribed
  diet. (The agent can still answer conversational questions —"how many calories
  is this?"— or suggest eating a bit more/less when you ask; that is conversation,
  not an automatic goal.)
- Not a social network nor a shared food catalog.
- Not a replacement for a nutrition professional.

The north star of v1 is to **reach a usable MVP quickly to validate** with real
users, not to cover many features.

---

## 2. Scope of v1

### In

- User sign-up and access (native Rails auth, already in place) with
  email/password **and Google OAuth** (sign up and sign in).
- **Bilingual English/Spanish** app: the whole interface is translated; user
  input is stored as-is and never translated.
- **Personal data** for the user (lightweight profile).
- **Theory**: three closed approaches (balanced, bulk, cut), read-only.
- **Foods**: per-user private catalog, with optional photo and values.
- **Meal history**: a progressive diary, from the simplest to the detailed.
- **Conversational agent** (voice + chat) able to read and do CRUD on all of the
  above on behalf of the user.

### Out (explicitly, for v1)

- Weekly planner / future menus.
- Shopping list.
- Automatic numeric goals or portion recommendations.
- Shared or global food catalog across users.
- Social features, sharing, following others.
- Accounts / organizations / multi-tenancy (firm decision, see CLAUDE.md).
- Native mobile app (v1 is web).
- Integrations with wearables or external nutrition databases.
- Sign-up from a marketing site (v1 sign-up lives inside the app).

---

## 3. User stories

Each story has an identifier so it can be referenced from commits and tests. The
**acceptance criteria** are the basis for tests: they translate almost 1:1 into
operation and integration tests.

### Account and access

**US-01 — Sign-up**
As a visitor I want to create an account with email and password to start using
the app.
- Sign-up is available without a session (`allow_unauthenticated_access`).
- With valid data the user is created and ends up signed in.
- A duplicate email or invalid password shows a translated error; nothing is
  created.

**US-02 — Sign in and out**
As a user I want to sign in and out to protect my data.
- Correct credentials sign in; incorrect ones show a translated error.
- Signing out invalidates the current session.

**US-02B — Sign up / in with Google**
As a visitor I want to use Google instead of a password to register and sign in.
- "Continue with Google" is available on both sign-up and sign-in, without a
  session.
- First time, a user is created from the Google identity and signed in; next
  time, the same identity signs into the same user.
- If the Google email matches an existing email/password account, the identity is
  linked to that account rather than creating a duplicate. *(linking policy to
  confirm, see §5)*
- Adds an external dependency (an OmniAuth Google strategy) that must keep
  `bin/rubocop` and `bin/brakeman` clean.

**US-03 — Interface language**
As a user I want to use the app in English or Spanish.
- Default language is Spanish (`es`); English (`en`) available.
- The preference is saved in the profile and persists across sessions.
- Every visible string goes through `t()`; there is no hardcoded text.

### Personal data

**US-04 — View and edit my profile**
As a user I want to record my personal data to give the agent context.
- Profile fields (all optional except language): language, and basic physical
  data (exact set TBD: e.g. sex, date of birth, height, weight, activity level).
- I can edit them at any time; changes persist.
- No personal data is required to use the diary.

### Theory

**US-05 — Read the theory**
As a user I want to read the three approaches (balanced, bulk, cut) to understand
how to focus my goal.
- The three approaches are fixed content, written by us, read-only.
- The content is available in English and Spanish.
- The user cannot create or edit theories (no personalized goals).

### Foods

**US-06 — Add a food to my catalog**
As a user I want to register a food I eat often (e.g. my favorite yogurt) with a
photo and its values.
- Fields: name (required), photo (optional), and optional nutritional values
  (calories and macros per reference quantity).
- The food is associated only with my user; nobody else sees it.

**US-07 — Manage my catalog**
As a user I want to view, edit and delete my foods.
- I only see my own foods.
- I can edit any field and delete a food.
- Deleting a food does not break the history entries that referenced it (it
  remains as an annotation with the data already captured). *(rule to confirm,
  see §5)*

### Meal history

**US-08 — Log a simple meal**
As a user I want to quickly note what I ate with just a title.
- I can create an entry with only a title (e.g. "salmon with potatoes") and a
  date/time.
- Nothing else is required.

**US-09 — Enrich an entry**
As a user I want to, whenever I want, add more detail to a meal.
- I can add a free-form description (e.g. "air-fryer salmon with olive oil").
- I can add per-food items with a quantity (e.g. "200 g of salmon").
- By default an item is **free text**: nothing forces me to use the catalog.
- Optionally, an item can **link to a food in my catalog** as an upgrade — that
  is what enables reuse and, where the food has values, nutritional data on the
  item. The catalog is for recurring foods, not a place I must register
  everything I eat.

**US-10 — View a day's meals**
As a user I want to see what I ate on a given day.
- The day's entries are listed in order.
- The screen is a **plain list**, not a totals dashboard: v1 does not compute or
  display macro/calorie sums on screen.
- Reading totals ("how many calories today?") is done by **asking the agent**,
  which sums only items that have nutritional values and reports the result as
  **partial** when some are missing (nothing is invented). *(if validation shows
  users want on-screen totals, they can be added later — see §5)*

**US-11 — Edit and delete entries**
As a user I want to correct or remove history entries.
- I can edit any field of an entry and its items.
- I can delete a whole entry.

### Conversational agent

**US-12 — Talk to the agent**
As a user I want to use the app by conversing, by text or by voice.
- I can write to the agent and get a reply.
- I can dictate by voice and have it transcribed into the conversation. *(most
  ambitious and highest technical-risk piece; see milestones §6)*
- The conversation replies in the user's interface language.

**US-13 — Operate through the agent**
As a user I want to do from the chat everything I can do on screen.
- Log meals (from simple to detailed), read them, edit them and delete them.
- Add and manage foods in my catalog.
- Read the theory and my personal data; edit my profile.
- The agent always operates on **my** data, never another user's.

**US-14 — Confirmation of sensitive actions**
As a user I want the agent to confirm before destructive actions.
- Deletions and bulk changes ask for confirmation before executing. *(scope to
  refine, see §5)*

---

## 4. Domain model (conceptual)

Entities and relationships only, no columns or migrations. Its purpose is to
surface ambiguities now.

- **User** — already exists (native auth). Owner of all their data. May
  authenticate by email/password and/or a linked Google identity.
- **Profile / personal data** — the user's lightweight profile (language +
  optional physical data). 1–1 with User. *(may live on User; TBD)*
- **Theory** — fixed content, three records (balanced, bulk, cut), with a version
  per language. Belongs to no user; read-only.
- **Food** — private catalog. Belongs to a User. Name, optional photo, optional
  nutritional values.
- **MealEntry** — a diary entry. Belongs to a User. Title, date/time, optional
  description, optional meal type.
- **MealItem** — a line inside an entry. Optionally links to a Food or stores free
  text; optional quantity and nutritional values.
- **Conversation** — the thread with the agent. Belongs to a User; contains
  messages. The agent acts as the user over their data.

Key relationships: `User 1–N Food`, `User 1–N MealEntry`, `MealEntry 1–N
MealItem`, `MealItem 0–1 Food`, `User 1–N Conversation`.

---

## 5. Business rules

1. **Progressive logging:** a `MealEntry` is valid with just a title and a date.
   The detail (description, items, quantities, macros) is always optional and
   additive.
2. **Macros only when there's data:** totals sum only items that have nutritional
   values; if any lack them the total is reported as **partial**, never estimated
   nor backfilled. In v1 these totals are surfaced by the **agent on request**,
   not by an on-screen dashboard.
3. **Per-user isolation:** a user only sees and operates on their own foods,
   entries and conversations. There is no shared data between users.
4. **Immutable theory:** the three theories are our content, read-only; the user
   does not edit them nor create personal variants.
5. **Language:** the whole UI is translated via `t()` (en/es, default es). User
   input (food names, titles, descriptions, messages) is stored as-is and not
   translated.
6. **Agent parity:** the agent cannot do anything the user cannot do on screen,
   nor bypass the rules above.

7. **Nutritional values are captured, not typed.** Calories, macros and a food's
   reference (`serving_kind`) are meant to be populated primarily from a **photo**
   (value extraction) and by the **agent** — not hand-entered. They are stored at
   the DB level precisely so those sources can fill them. **Manual entry stays
   minimal:** a food needs only a name (a photo is the richest input); a meal
   entry needs only a title. Every nutritional field is optional and lives behind
   progressive disclosure ("add details"), never a required wall of inputs.

**Decisions closed (2026-07-06), now firm rules for Milestone 2:**

- **`Food` deletion → `MealItem` keeps its snapshot** (§US-07). A `MealItem` is
  self-contained: it stores its own name and a copy of the food's values at log
  time. Deleting the food nulls the link (`dependent: :nullify`); the item stays
  as an annotation. It does **not** become bare free text nor block the deletion.
- **Reference quantity = `serving_kind`** on `Food`: `weight` (values per 100 g),
  `volume` (per 100 ml) or `unit` (per 1 unit). Covers weight foods and countable
  foods without forcing grams. **Optional** (nil until chosen — like the values,
  it can be filled later from a photo/agent; a new form pre-selects nothing).
  (See `docs/planning/plan-milestone-2.md`.)

- **Profile fields (§US-04) closed (2026-07-07):** all optional, on `User`,
  metric — `name`, `sex` (female/male/other), `date_of_birth`, `height_cm`,
  `weight_kg`, plus `language`. `goal` (balanced/bulk/cut) is stored on `User`
  too but **chosen from the Home hub** (its Objetivo selector), not the profile
  and not Theory. No `activity_level` in v1.

- **Navigation reshaped (2026-07-07):** the app now opens on a **Home hub** (`/`,
  a card per section) instead of the agent; there is **no mobile bottom bar**
  (sections navigate with a back chevron, up one level); the **agent moves to
  `/agent`** and is the dark, always-reachable card on Home (still the
  differentiator). The `goal` selector lives on Home (see above). See
  `docs/views.md`.

**Open decisions (to close before touching that part's code):**

- Scope of the agent's action confirmation (§US-14).
- Whether voice is in v1 or a fast-follow of the agent milestone.
- Whether to add on-screen daily totals after validating (v1 keeps them
  agent-only, §US-10).
- Photo → nutritional-value extraction: the mechanism (on-device? via the agent?
  external service?) is designed with the agent milestone; M2 only stores the
  values so it can populate them.

---

## 6. Milestones

Each milestone is deliverable and usable on its own. The agent is built last
because it relies on the rest of the operations already existing.

**Milestone 0 — Visual foundation** *(prerequisite, produced separately)*
A design system extracted from a short mockup exploration, before building any
real UI. Constraints for that exploration: plain CSS only (design tokens as CSS
custom properties — no Tailwind or CSS frameworks, per CLAUDE.md); the
conversational surface (chat/voice) is a first-class component, not an
afterthought; components must survive longer Spanish strings (en/es); web,
mobile-first, responsive. Deliverable is scoped to tokens + core components
(buttons, forms, cards, the chat surface), not an exhaustive catalog.

**Milestone 1 — Account and language base**
Sign-up, login/logout, language preference, editable profile. The app boots, you
sign up and see it in your language. *(US-01 to US-04)*

**Milestone 2 — Meal diary**
Private foods and progressive meal logging with a daily summary. The core value
already works on screen. *(US-06 to US-11)*

**Milestone 3 — Theory**
The three approaches loaded and readable in both languages. *(US-05)*

**Milestone 4 — Agent (chat)**
The agent operates by text over everything in the previous milestones on the
user's data, with confirmation of sensitive actions. *(US-12 text, US-13, US-14)*

**Milestone 5 — Voice**
Voice input over the already-working agent. It is the riskiest piece; it is
isolated at the end so it does not block validating the rest. *(US-12 voice)*

---

## 7. How we use this document

- Before building a story, its section and criteria are re-read.
- Acceptance criteria drive the tests (operation + integration), per the CLAUDE.md
  rules.
- If a decision changes during development, it is updated **here first** and then
  in the code, so the document stays the source of truth.
- The "open decisions" (§5) are closed one by one and moved into firm rules.
