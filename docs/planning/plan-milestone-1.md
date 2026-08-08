# Implementation plan — Milestone 1 (Auth + Shell + Visual core)

> Execution plan for the first development session. One phase per slice; each
> ships with green CI (`bin/rails test && bin/rubocop && bin/brakeman -q`) before
> the next. Derived from `docs/build-brief-auth-shell.md`, `docs/requirements-v1.md`
> and `docs/design-system.md`. **Read those before each phase.**
>
> **Status:** approved to execute · **Date:** 2026-07-06

## Decisions closed in discussion (2026-07-06)

- **Password policy (registration):** minimum 8 chars **with a confirmation
  field** (`password` + `password_confirmation`).
- **Google-only accounts:** `password_digest` becomes **nullable** and the model
  uses `has_secure_password validations: false` with our own password
  validations. A user is valid if it has a password **or** a linked identity.
- **Google identity storage:** separate **`identities`** table
  (`provider`, `uid`, `user_id`), never columns on `User`. Returning users are
  matched by `uid`; email only decides the first link.
- **OAuth testing:** heavy **operation** unit tests (plain hash, no OmniAuth, no
  HTTP) covering new/link/same-user; **one** controller integration test with
  `OmniAuth.config.test_mode` (minimal, unavoidable mock); the real Google button
  is tested manually by Mario. No real network in tests.
- **Styleguide route:** **not** built. Visual verification happens on real
  screens (shell + auth).
- **Default language:** **`es`** (Spanish); `en` available. This overrides the
  `en` default stated in `requirements-v1.md` §US-03 / rule 5 and
  `design-system.md` §2, §5 — those docs are updated in Phase 5 (docs-first).

## Technical findings that shape the work (verified)

- `stylesheet_link_tag :app` links a **single** `application.css`; Propshaft does
  **not** concatenate. Modular CSS is loaded via `@import url("…")` in
  `application.css`. **`@import url(...)` is digested; bare `@import "x.css"` is
  NOT** (→ 404 in production). `url()` for fonts is rewritten; `app/assets/fonts`
  is already on the asset path.
- Native auth is kept intact. The only override needed: unauthenticated users
  land on **registration**, not sign-in.

---

## Phase 1 — Visual core

**Goal:** design tokens + font + base/buttons/forms CSS wired through
`application.css`. No screen of its own (styleguide skipped); verified visually
in Phase 2/3.

**Changes**
- `app/assets/stylesheets/tokens.css` — `:root` custom properties from
  design-system §3: colors (Palette A), `--gradient-agent`, `--font-ui`, type
  scale, space scale (`4…64`), radii, elevation shadows, control sizes, focus ring.
- `app/assets/stylesheets/base.css` — `@font-face` for Adwaita Sans
  (`src:url("AdwaitaSans.woff2")`, `font-weight:100 900`, `font-display:swap`),
  CSS reset, base typography (body font/size/line-height, headings tight tracking
  + `text-wrap: balance`, eyebrow uppercase tracking), `--color-bg` on body,
  `@media (prefers-reduced-motion: reduce)` scaffold.
- `app/assets/stylesheets/buttons.css` — `.btn`, `--primary`, `--danger`,
  `--ghost`, `--google`; size modifiers; focus ring.
- `app/assets/stylesheets/forms.css` — `.field`, `.field__label`,
  `.field__control`, `.field__hint`, `.field--error`, `.field__error`, `.divider`.
- `app/assets/stylesheets/application.css` — replace the sprockets-era comment
  with an entry manifest: `@import url("tokens.css");` then base/buttons/forms.

**Tests:** none (CSS only). **Done:** app boots, `application.css` compiles and
pulls every module (checked by rendering an existing screen), CI green.

---

## Phase 2 — Shell (signed-in layout + navigation + agent landing)

**Goal:** signed-in shell — desktop collapsible sidebar / mobile bottom bar
(Option A) — with the agent's **empty landing surface** as root. Section routes
are stubs. Nav works without JS; sidebar collapse via minimal Stimulus.

**Changes**
- Routes: `root "agent#show"` (replaces `home#index`); stub routes
  `diary`, `foods`, `theory`, `profile` (English route/controller names; Spanish
  labels via `t()`). Remove `home` controller/view.
- `AgentController#show` (the landing); stub controllers `DiaryController`,
  `FoodsController`, `TheoryController`, `ProfilesController` (placeholder view
  each, titled via `t()`).
- Signed-in layout: sidebar + bottom bar + topbar partials. Central agent button
  **raised** in sections, **flat-active** on the agent (flag from the current
  section passed to the layout).
- Agent landing view: topbar + empty state + composer (inert — no submit yet).
- `app/assets/stylesheets/shell.css` — `.sidebar` (+ collapsed), `.bottom-bar`
  + `.bottom-bar__agent`, `.topbar`. Must survive longer `es` strings.
- Stimulus `sidebar_controller.js` — toggle collapsed state; nav usable with JS off.
- Override `request_authentication` (in `ApplicationController`) → redirect
  unauthenticated users to `new_registration_path`, preserving `return_to`.
- Locale keys (`en`/`es`) for nav labels, section titles, agent empty state.

**Tests (integration):** signed-in user gets the agent landing at root; each stub
section renders under the shell; unauthenticated root → redirected to
registration. Assert against `I18n.t(...)`.

**Done:** shell renders in Palette A + Adwaita Sans on desktop and mobile widths;
CI green.

> Note: `RegistrationsController` doesn't exist until Phase 3, so
> `new_registration_path` is added first (empty action ok) or the redirect target
> is finalized in Phase 3. Session fixtures are used to exercise the signed-in shell.

---

## Phase 3 — Registration (+ restyle the whole auth surface)

**Goal:** email/password sign-up on top of native auth; the auth screens
(registration, sign-in, passwords) get the real design (desktop split panel /
mobile full-screen form).

**Changes**
- `RegistrationsController#new/create` (`allow_unauthenticated_access`); thin —
  delegates to the operation.
- `app/models/user/register.rb` — `extend Callable`; builds + saves the user with
  password, returns success/errors; signs in on success (session started by the
  controller).
- `User` model evolves to the final auth shape:
  ```ruby
  has_secure_password validations: false
  validates :password, length: { minimum: 8 }, confirmation: true, allow_blank: true
  validates :password, presence: true, on: :create   # relaxed in Phase 4 for Google
  ```
- Restyle `sessions/new`, `passwords/new`, `passwords/edit` and the new
  registration view with `.field` / `.btn` components; **remove inline
  `style="color:red"`**. Error UI: form-level banner (danger tint) + offending
  field red + inline message, all via `t()`.
- Unauthenticated landing = registration (finalize the Phase 2 redirect).
  "Sign in" is one tap away from registration and vice-versa.
- Locale keys (`en`/`es`) for registration + error messages.

**Tests**
- Operation: valid data creates a user; duplicate email → error, nothing created;
  password < 8 → error; mismatched confirmation → error.
- Integration: `new` reachable without a session; successful `create` signs in
  and redirects; invalid input re-renders with translated errors and creates
  nothing. Assert `I18n.t(...)`.

**Done:** US-01 satisfied; auth surface styled; CI green.

---

## Phase 4 — Google OAuth

**Goal:** "Continue with Google" on both auth screens; callback creates-or-links
per policy. Rubocop + Brakeman clean.

**Changes**
- Gemfile: `omniauth-google-oauth2`, `omniauth-rails_csrf_protection`.
- `config/initializers/omniauth.rb` — provider config; client id/secret from
  Rails credentials with ENV fallback for dev (Mario provisions the real OAuth
  client + secrets later; not required for tests).
- Migration: create `identities` (`provider`, `uid`, `user_id`, timestamps),
  unique index on `(provider, uid)`, index + FK on `user_id`; make
  `users.password_digest` **nullable**.
- `Identity` model (`belongs_to :user`); `User has_many :identities, dependent: :destroy`.
- Relax `User` password presence → model rule: valid with a password **or** an
  identity:
  ```ruby
  validate :authenticatable, on: :create
  # password validations stay allow_blank: true
  ```
- `app/models/user/from_google.rb` (`extend Callable`) — the 3-step policy:
  find by `(provider, uid)` → else find user by email and link → else create
  user + identity. Returns the user.
- Callback controller (`allow_unauthenticated_access`) + route
  `get "/auth/:provider/callback"` and the failure route; reads
  `request.env["omniauth.auth"]`, calls the operation, starts a session.
- `.btn--google` on registration + sign-in (POST via
  `omniauth-rails_csrf_protection`, i.e. `button_to`).
- Locale keys for the Google button + auth-failure message.

**Tests**
- Operation (no OmniAuth, plain hash): new identity → creates user+identity;
  existing email → links, no duplicate user; existing `(provider, uid)` → returns
  same user.
- Integration (`OmniAuth.config.test_mode`, one `mock_auth`): callback signs in
  and redirects; failure path shows a translated error.

**Done:** US-02B satisfied; `bin/rubocop` + `bin/brakeman -q` clean; CI green.
Real Google login verified manually by Mario once credentials exist.

---

## Phase 5 — Language + minimal profile

**Goal:** persist `User.language`; apply it after login, browser
`Accept-Language` before; minimal profile screen to view/edit language.

**Changes**
- Migration: add `users.language` (string, default `"es"`, `null: false`).
- `User`: `validates :language, inclusion: { in: %w[en es] }`.
- `config/application.rb`: `default_locale = :es`, `available_locales = %i[en es]`.
- `ApplicationController` `around_action :switch_locale` — locale =
  `Current.user&.language` || first `en`/`es` in `Accept-Language` || `:es`.
- Update `requirements-v1.md` §US-03 + rule 5 and `design-system.md` §2, §5 to
  state default `es` (docs-first), before touching config.
- `ProfilesController#show/update` (language only; physical fields deferred);
  `.lang-toggle`. Route `resource :profile`.
- `Profile::UpdateLanguage` operation if the update needs more than a bare
  `update` (kept thin otherwise).
- Locale keys for the profile screen.

**Tests**
- Model: language inclusion (rejects `fr`); default is `es`.
- Integration: signed-in user's locale follows `User.language`; logged-out
  request follows `Accept-Language`; profile update persists language across
  sessions. Assert `I18n.t(...)`.

**Done:** US-03 + US-04 (minimal) satisfied; no hardcoded strings; CI green.

---

## Execution protocol

- Build **one phase at a time**; show it and get a nod before the next
  (per the build brief).
- Every phase ends with `bin/rails test && bin/rubocop && bin/brakeman -q` green.
- If a decision changes mid-flight, update `requirements-v1.md` / `design-system.md`
  **first**, then this plan, then the code.
- Reflect the closed US-02B linking policy in `requirements-v1.md` §5 (Phase 4).
