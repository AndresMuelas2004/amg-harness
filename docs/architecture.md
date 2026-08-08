# FitMeal — Architecture & Conventions

> How we build here. Read this before your first change. It is the stable guide
> to *where things go* and *the rules we always follow* — not a changelog. Keep
> it evergreen: only edit when a convention actually changes.

## Stack

Rails 8.1 · PostgreSQL · Propshaft · importmap (no bundler/node) · Turbo +
Stimulus · plain CSS · Active Storage. Background jobs / cache / cable run on the
`solid_*` adapters (database-backed, no Redis). Ruby version in `.ruby-version`.

- `bin/setup` — installs, prepares the DB, seeds a dev account, boots the server.
- `bin/dev` — runs the server.
- `bin/rails test && bin/rubocop && bin/brakeman -q` — must be green before "done".

## Where logic lives

Three homes, in order of preference — reach for the simplest that fits:

1. **Controller** — orchestrates a request: load, call, redirect/render. Never
   computes. See below.
2. **Model method / callback** — behaviour that belongs to one record. The
   canonical example is `MealItem#snapshot_from_food` (`app/models/meal_item.rb`):
   a `before_validation` that copies a food's values onto a logged item so the
   entry stays self-contained. If it's one record's own rule, it lives on the model.
3. **Operation** — a PORO under `app/models/<model>/<operation>.rb` that `extend`s
   `Callable` and is invoked as `Model::Operation.call(args)`. This is the seam for
   multi-step work or side effects: `User::Register`, `User::FromGoogle`. Start one
   when a controller action would otherwise do more than orchestrate, or when the
   step will grow side effects (welcome email, defaults) later.

There is **no `app/services` and no `app/middleware`** — that layering is a
deliberate no. Shared behaviour goes in a concern under `app/models/concerns/`
(e.g. `Callable`).

## Controllers

Thin. They load, call, and respond — nothing else.

- **Ownership is always scoped through `Current.user`.** Load records as
  `Current.user.foods.find(...)`, never `Food.find(...)`. This is how a user can
  only ever touch their own data; it is not optional. `Current.user` (backed by
  `Current.session`) is the only request context — see Authentication below.
- Respond with `redirect_to ..., notice:`/`alert:` on success paths and
  `render :action, status: :unprocessable_entity` on validation failure. Follow
  the shape already in `FoodsController` / `MealEntriesController`.
- Strong params in a private method at the bottom.
- Every user-facing message goes through `t(".key")` (lazy, controller-scoped).

## Models & concerns

- **Enums are stored as strings**, mapped explicitly
  (`enum :goal, { balanced: "balanced", ... }`). Whether a value is required is a
  per-field decision, not a blanket rule — some enums allow nil, some don't.
- Normalize inbound data with `normalizes` (trim names, downcase emails) so the
  rest of the app sees clean values.
- Keep record-specific rules (validations, small derived methods) on the model;
  promote to an operation only when more than one record or a side effect is
  involved.

## Authentication & request context

Native Rails 8 auth — no Devise. Three pieces:

- `app/controllers/concerns/authentication.rb` — every controller requires a
  session; opt a controller out with `allow_unauthenticated_access`.
- `app/models/current.rb` — `Current.session` and the delegated `Current.user`.
- `app/models/session.rb` — the persisted session, keyed by a signed cookie.

Email/password (`has_secure_password validations: false`, our own rules on
`User`) **and** Google OAuth coexist: a Google login is a row in `identities`
(`provider` + `uid`), and a user is valid with a password **or** a linked
identity. Google create-or-link logic is `User::FromGoogle`. Locale is chosen per
request in `ApplicationController#switch_locale` (saved language → browser
`Accept-Language` → default `es`).

## Internationalization

- **No hardcoded user-facing strings — ever.** Everything through `t()`.
- Locales `en` and `es`, default **`es`**; the two files stay in lockstep.
- Keys are **snake_case**, values in **double quotes**. Prefer lazy keys
  (`t(".saved")`) so a key tracks its controller/view.
- CI runs **i18n-tasks** (`missing` + `unused`) to keep `es`/`en` in lockstep and
  catch dead keys. Keys used dynamically (e.g. `l(date, format: :diary_day)`,
  mailer subjects) are whitelisted in `config/i18n-tasks.yml` — add to that list,
  don't delete the key.

## Testing

- Minitest + **fixtures** (`test/fixtures/*.yml`). No factories.
- Everything ships with tests: **model/operation tests + controller integration
  tests** (jobs and mailers when they exist).
- **Never system/browser tests.** UI is verified on rendered screens, by hand.
- One scenario per test, no conditionals inside a test.
- Integration tests assert against `I18n.t(...)`, never literal strings.
- Sign a user in with `sign_in_as(users(:one))` (`test/test_helpers/`).

## Frontend

Plain CSS, tokens-first, mobile-first. The full view-building guide — tokens, the
CSS file map, and the reusable components to build on before writing new ones —
is **`docs/views.md`**. Read it before building or changing a screen.

## Git & CI

- Branch off `master`; open a PR against it. `master` stays green.
- CI (GitHub Actions) runs on every PR: tests, RuboCop, Brakeman, dependency
  audits, and the locale-sync check (i18n-tasks). The local equivalent is the
  "before done" command above.
- Keep migrations forward-only; the committed `db/schema.rb` is the source of truth.

## Product & docs map

- **No multi-tenancy** — no accounts or organizations. A decision, not a TODO.
- Product scope and the *why* behind features live in `docs/requirements-v1.md`
  (the product vision for v1 — it may evolve). Loose, dated work plans live in
  `docs/planning/`. This file, `docs/views.md`, and `docs/ci.md` are the evergreen guides.
