# Implementation plan — Milestone 4 (Agent: chat over the whole app)

> Execution plan for the agent milestone — the product differentiator. One phase
> per slice; each ships with green CI (`bin/rails test && bin/rubocop &&
> bin/brakeman -q`) before the next. Derived from `docs/requirements-v1.md`
> (US-12 text, US-13, US-14) and the architecture research (ruby_llm + the
> reference app `sites/rails/web`). **Read those before each phase.**
>
> **Status:** approved to execute · **Date:** 2026-07-08

## The framing

The agent is a **conversational surface over everything the previous milestones
built**. It reads and does CRUD on the user's data *as the user*, never more than
the user can do on screen (requirements rule 6, "agent parity"). It is the piece
that surfaces day totals (requirements US-10 / rule 2: the diary shows no totals;
the agent sums, and reports **partial** when data is missing, never invents).

We lean on **`ruby_llm`** for all the plumbing (persistence via `acts_as_*`,
the tool-calling loop, streaming, multimodal). We borrow the *shape* of the
reference app (`sites/rails/web`) but **drop most of its complexity**: it is a
multi-tenant SaaS with roles, permissions and billing; FitMeal is single-tenant,
single-role (the data owner), no billing. So no `Scopeable`, no role
`ToolLoader`, no cost ledger, no OAuth for the internal chat.

## Decisions closed in discussion (2026-07-08)

- **No MCP loopback (the key architectural call).** The reference app's internal
  chat talks to its *own* MCP server over HTTP (mint OAuth token → HTTP → re-auth
  → tool → HTTP back) so one tool implementation serves both the chat and external
  agents. FitMeal does **not** do this. The chat and the tools live in the same
  process, so the chat **calls the tools directly, in-process**. The tool body
  depends only on `Current.user` — exactly like a controller. MCP for external
  agents is a **thin adapter over the same tool classes**, added later (Phase 6,
  fast-follow), and is the *only* place HTTP + OAuth appear. The network hop is
  paid only by callers who are genuinely remote.
- **Identity = `Current.user`, set in the job.** `LLM::ChatStreamJob` sets
  `Current.user = chat.user` at the top; tools then use `Current.user.foods…`,
  `Current.user.meal_entries…` like the rest of the app. Rails resets
  `CurrentAttributes` between job executions, so there is no cross-user bleed. No
  `server_context` plumbing, no new ownership pattern.
- **Model names: `Chat` / `Message` / `ToolCall`** (backed by
  `acts_as_chat/message/tool_call`). Matches the reference app and `acts_as_*`
  defaults. (`requirements-v1.md` §4 says "Conversation" — reword there to "Chat"
  when this ships, docs-first.)
- **The agent is a *section*, not a REST resource.** Keep `AgentController#show`
  at `/agent` (consistent with `diary#show` / `theory#show`, already built). The
  chat is the user's one `Chat`; the section renders it. Posting a message is the
  one real resource: `resources :messages, only: :create` → `MessagesController`.
- **Daily chat, no history UI in v1 (closed 2026-07-08).** One `Chat` per user per
  day; `/agent` opens today's — that is all the user sees. Mirrors the
  day-structured diary and bounds context/cost. Past daily chats are **persisted
  but not surfaced** in v1: no archive, no viewer. Read-only history was rejected
  (you'd see a thread you can't use — worst of both). The durable memory is the
  **diary + profile (read via tools), not the transcript**, so hiding history in v1
  costs almost nothing.
  - **The future upgrade (post-v1), designed-for here:** *writable/resumable chats
    + a cross-day memory layer, shipped together.* Chats stay discrete daily units;
    you'll be able to jump into a past chat and **continue it** (today's date
    injected for the agent; today's chat untouched — you switch between discrete
    chats, nothing merges). The one property to handle then: a resumed chat holds
    messages from two dates, so its transcript gets day-markers the agent sees.
    Meanwhile distilled user facts (goal, preferences) live in profile + memory so
    every day's agent already knows them — which is what makes continuity feel good
    without leaning on old transcripts. Not multi-thread / user-named chats.
- **Provider = OpenRouter.** One key behind all providers → rotating models is
  changing a string. Not Anthropic-direct.
- **KEEP the ruby_llm registry table (reversed during Phase 1).** We planned to
  skip the `models` table, but the new (non-deprecated) `acts_as` API is
  association-based and expects it — the pre-cleared fallback. Kept it. Bonus we
  didn't expect: ruby_llm's catalog **already carries current OpenRouter Claude
  models with real pricing** (`anthropic/claude-sonnet-4.6`, `-haiku-4.5`,
  `-opus-4.8`, …), so `message.cost` / `chat.cost` come **for free** once a model
  resolves — no hand-maintained price map. `LLM::ModelConfig` therefore shrinks to
  just *which* models we rotate + the default (no prices).
- **No global default model; model chosen per call.** `config.default_model` is
  left `nil`, so a chat carries **no model until it first talks** and creating one
  never triggers model resolution (no API key needed just to persist a chat — this
  is what lets the model tests run keyless in CI). The job sets the model
  explicitly at call time from `LLM::ModelConfig`, and **each message records its
  own model** — better for cost tracking while rotating than a per-chat model.
- **Cost tracking from day one.** `acts_as_message` persists tokens + `model_id`
  per message; cost derives from the registry's pricing (above). No billing
  ledger — just faithful per-message usage.
- **US-14 confirmation = Nivel 0 (judgment-based, no machinery).** A food diary is
  low-stakes (worst case: re-add a meal). No preview→confirm protocol in v1.
  Instead the system prompt gives the model criteria: *execute a deletion only if
  you are 100% sure the user wants exactly that deleted; if there is any ambiguity
  (which meal, how many, which day), confirm in one sentence first.* If validation
  ever shows accidental bulk deletes, Nivel 1 (server-resolved preview→confirm on
  **multi-row deletes only**, via Solid Cache) is additive and per-tool — no
  re-architecture. The seam is documented but not built.
- **Streaming via Turbo + solid_cable, markdown rendered client-side.** One Solid
  Queue job streams chunks; `turbo_stream_from [chat, :messages]` broadcasts them;
  a Stimulus controller renders markdown incrementally (marked + DOMPurify, pinned
  via importmap). The server only ever streams plain text into a hidden `raw` div.
- **Start with 3 tools, then iterate.** Phase 3 wires the whole pipe with
  `log_meal` / `list_day` / `day_totals` (write · read · compute — proves the
  headline "how many calories today?"). Full parity is fanned out in Phase 5.

## Technical findings that shape the work (from the research)

- `acts_as_message` **must not** validate `content` presence — streaming creates an
  empty assistant message first, then fills it. A presence validation breaks it.
- Streamed chunks can arrive **out of order** over ActionCable. Render into a
  hidden per-message `raw` div and reconcile client-side; do not assume order.
- **Per-chunk token counts are unreliable** — read final totals from the returned
  `Message` (persisted by `acts_as_message`).
- Treat **all tool `execute` arguments as untrusted** (model-generated): validate,
  never interpolate into SQL/`system`, always scope through `Current.user`.
- After a tool-using turn mutates data, refresh the rest of the page **post-turn**
  (a single Turbo refresh), never mid-stream — the reference app's code records
  that mid-turn morphs wiped the in-flight message.
- ruby_llm runs the full tool loop **inside one `chat.complete`**; tools return
  plain text/markdown (not JSON) that the model rephrases in the user's language.

---

## Phase 1 — Foundations (gem, config, models, migrations) ✅ DONE (2026-07-08)

**Goal:** ruby_llm installed and configured for OpenRouter; `Chat` / `Message` /
`ToolCall` persisted and associated to `User`; the user's daily chat is
find-or-createable. No UI, no LLM call — proven in the console and by model tests.

**As built**
- Gemfile: `gem "ruby_llm", "~> 1.16"` (pinned below the breaking 2.0 line).
- `bin/rails generate ruby_llm:install` → kept its `chats` / `messages` /
  `tool_calls` / **`models`** migrations and the four `acts_as_*` models; removed
  the unused generated dirs (`app/agents|tools|schemas|prompts`) — the engine lives
  under `app/models/llm/`.
- `config/initializers/ruby_llm.rb` — `openrouter_api_key` from ENV → credentials;
  **`default_model = nil`** (model set per call, so chat creation needs no key);
  `use_new_acts_as = true`.
- `config/initializers/inflections.rb` — acronym `LLM` (Zeitwerk autoloads
  `app/models/llm/*` as `LLM::*`).
- `app/models/chat.rb` — `acts_as_chat`; `belongs_to :user`; `generated_on` (date)
  + `validates :generated_on, presence:, uniqueness: { scope: :user_id }`; DB
  unique index on `(user_id, generated_on)`.
- `app/models/message.rb` / `tool_call.rb` / `model.rb` — generator defaults
  (`acts_as_message` keeps `has_many_attached :attachments`; **no** `content`
  presence validation).
- `app/models/user.rb` — `has_many :chats, dependent: :destroy`.
- `app/models/llm/model_config.rb` — `ROTATION` (OpenRouter Claude ids) +
  `DEFAULT_ID`; `default_id` / `rotation` / `known?`. **No prices** — the registry
  carries them.
- `app/models/llm/chat_for.rb` — `extend Callable`;
  `LLM::ChatFor.call(user, date = Date.current)` find-or-creates that day's chat.

**Tests (green)**
- `chat_test` — valid with user + generated_on; requires generated_on; one chat
  per user per day; the same day is free for another user.
- `llm/chat_for_test` — same-day returns the same chat; a different date a distinct
  one; scoped to the given user.
- `llm/model_config_test` — the default is in the rotation set; `known?` recognizes
  a rotation model and rejects others.

**Done:** `bin/rails test && bin/rubocop && bin/brakeman -q` green (134 tests).
Console: `LLM::ChatFor.call(User.first)` returns today's chat (model nil until it
talks), idempotent per day, keyless.

---

## Phase 2 — Instructions & context (the system prompt) ✅ DONE (2026-07-08)

**Goal:** the agent's identity, principles and live user context, assembled into
one system-prompt string — testable without a network call.

**Prompt philosophy (Mario, 2026-07-08):** principles, not examples — *teach it to
fish, don't hand it the fish*. No "if the user says X, do Y" scripts; give the
agent identity and values and trust its judgment per context. base.md is written
that way and stays that way.

**As built**
- `app/models/llm/prompts/base.md` — persona + principles, all example-free:
  identity (acts for the user over their own data; their hands + memory) · honesty
  (ground every claim in tool data; name what's missing; *a partial truth beats a
  complete fiction*) · parity (only what the user could do on screen) · autonomy
  (help/advise when asked; don't impose plans or targets) · care with
  destructive/irreversible actions (act on clear intent, else confirm briefly) ·
  reply in the user's language, never translate their data · relative dates against
  today. No medical role, minimal hedging.
- `app/models/llm/instructions.rb` — `extend Callable`; `LLM::Instructions.call(user)`
  reads base.md and appends a small live **Context** block: today's date (English,
  strftime), name, language directive (es→Spanish / en→English), goal
  (balanced/bulk/cut, phrased), and present profile only (sex, DOB→age, height cm,
  weight kg via `%g`). **Data (diary/foods) is NOT embedded — tools fetch it.**
  Skip-nil throughout (no "unknown" noise).

**Tests (green):** `llm/instructions_test` — persona + today's date present; reply
directed in Spanish (default) / English; goal included when set; profile bits with
units; empty-profile user yields a clean prompt (no nils, no empty Profile/goal
lines); age computed from DOB.

**Done:** `bin/rails test && bin/rubocop && bin/brakeman -q` green (141 tests).
Prompt wording will be tuned live once the agent runs (Phase 3).

---

## Phase 3 — The pipeline end-to-end (3 tools, streaming, UI) ✅ DONE (2026-07-09) · live smoke passed (DeepSeek V4 Pro streams + renders)

**Goal:** a working chat. You open `/agent`, type, and the agent answers by
streaming — and can `log_meal`, `list_day`, `day_totals` over your real data.
This is the whole tube: message in → job → `complete` with tools + instructions →
streamed answer → persisted. Everything after is more tools and polish.

**As built — deltas from the sketch below:**
- **Identity:** `Current` extended (`attribute :session, :user`; `user` falls back
  to the session). The job sets `Current.user = chat.user` and tools scope through
  `Current.user` exactly like controllers. Reset in `ensure`.
- **Streaming design:** the job streams into a single `#answer_stream` target
  (full-content replace per chunk → order-safe over ActionCable); on completion it
  inserts the persisted assistant bubble *before* `#answer_stream` and clears it.
  The controller returns a Turbo Stream (user bubble + thinking indicator);
  broadcasts are explicit (no `Message.broadcasts_to`). Tool-call / tool-result
  messages are not shown.
- **Markdown = server-side (redcarpet), not client-side.** The sandbox blocked
  importmap/jspm vendoring, so — per the pre-agreed fallback — the agent's Markdown
  is rendered to a sanitized HTML allowlist by `MessagesHelper#markdown`, applied
  to both the streaming buffer and persisted bubbles. No `marked`/`dompurify`, no
  runtime CDN. (Client-side progressive rendering can replace it later if wanted.)
- **Model per call:** the job calls `.with_model(LLM::ModelConfig.default_id)` (no
  global default; resolves from the catalog, needs the key — present in prod/dev).
- **Dev runs the turn in-process:** the development queue adapter is `async`, so
  `perform_later` runs the job without a separate worker — `bin/dev` is enough for
  the smoke. Tests use plain Minitest (no Mocha/`minitest/mock`): tools tested
  directly, the job's `complete` replaced by a singleton method, controllers assert
  enqueue. Full CI green (167 tests).

**Changes**
- `app/models/llm/tools/base.rb` — `RubyLLM::Tool` subclass with shared helpers
  (access to `Current.user`, small formatting/i18n helpers). All tools inherit it.
- First tools (`app/models/llm/tools/`):
  - `log_meal.rb` — create a `MealEntry` for a day (title + optional meal_type),
    via `Current.user.meal_entries`. Write.
  - `list_day.rb` — the day's entries in `meal_type` order (reuses the existing
    diary scope). Read; returns concise markdown, no invented totals.
  - `day_totals.rb` — sum calories/macros over a day's items, **only** those with
    values; report the result and flag it **partial** when some items lack data.
    Compute.
- `app/models/llm/tools.rb` — `LLM::Tools.all` → the enabled tool list (just these
  three for now; grows in Phase 5).
- `app/jobs/llm/chat_stream_job.rb` — Solid Queue. Sets `Current.user = chat.user`;
  runs `chat.with_instructions(LLM::Instructions.call(user)).with_tools(*LLM::Tools.all)
  .complete { |chunk| broadcast chunk }`; broadcasts a "thinking" indicator, the
  empty assistant container on the first chunk, then appends chunk text into the
  hidden `raw` div; finalizes on turn end. Error taxonomy: retryable
  (rate-limit/timeout/server) vs non-retryable, minimal.
- `app/models/message.rb` — Turbo broadcast: `broadcasts_to ->(m) { [m.chat, :messages] }`
  + a `broadcast_append_chunk`.
- `app/controllers/agent_controller.rb#show` — load `LLM::ChatFor.call(Current.user)`
  (today's chat) and its messages; render the conversation surface. (No history UI
  in v1 — past chats are persisted but not surfaced; see the daily-chat decision.)
- `app/controllers/messages_controller.rb#create` — append the user message to the
  chat, `LLM::ChatStreamJob.perform_later(chat)`, respond `head :ok` (the user
  bubble arrives via the model's `after_create_commit` broadcast, the answer via
  the job). Scoped through `Current.user`.
- Routes: `resources :messages, only: :create`.
- Views:
  - `app/views/agent/show.html.erb` (evolve) — `turbo_stream_from [@chat, :messages]`,
    the messages list, and the (now live) composer. Empty state when no messages.
  - `app/views/messages/_user.html.erb`, `_assistant.html.erb` (hidden `raw` div +
    visible rendered div).
  - `app/views/shell/_composer.html.erb` (evolve) — remove `disabled`; wire to the
    composer controller; posts to `messages#create`.
- Stimulus (`app/javascript/controllers/`):
  - `composer_controller.js` — enter-to-send, min length, busy state, clear on
    turn end.
  - `markdown_stream_controller.js` — `MutationObserver` on the `raw` div →
    debounced `marked` + `DOMPurify` into the visible div.
  - `auto_scroll_controller.js` — keep the view pinned to the latest message.
- `config/importmap.rb` — pin `marked`, `dompurify`.
- `app/assets/stylesheets/agent.css` — the conversation surface (message bubbles,
  streaming cursor, active composer) using the existing `--color-agent-*` /
  `--gradient-agent` / `--shadow-agent` tokens. Update `docs/views.md` stylesheet
  map + component inventory.
- Locale keys (`en`/`es`) for the agent surface chrome (composer placeholder,
  thinking label, empty state, errors). The agent's *replies* are generated in the
  user's language by the prompt, not via `t()`.

**Tests**
- Tools (direct, no LLM): `log_meal` creates an entry scoped to the user;
  `list_day` returns only that user's day; `day_totals` sums only valued items and
  marks partial when some lack values; a tool never reaches another user's data.
- Job: stub `chat.complete` (raise a RubyLLM error → asserts classification;
  yield chunks → asserts broadcasts). Assert `Current.user` is set and reset.
- Integration: `messages#create` appends the user message and **enqueues** the job
  (`assert_enqueued_with`); unauthenticated is redirected; another user's chat is
  unreachable. Assert against `I18n.t(...)`.

**Done:** US-12 (text) minimally satisfied and the diary is operable by chat for
those three actions; streaming works on desktop and mobile widths; CI green.

---

## Phase 4 — Cost tracking

**Goal:** see what each model costs while we rotate — faithfully, without a
billing ledger.

**Changes**
- Confirm `acts_as_message` persists `input_tokens` / `output_tokens` /
  `cached_tokens` + `model_id` per assistant message (free from the gem).
- `app/models/llm/cost.rb` — `LLM::Cost.for(message)` = tokens × price from
  `LLM::ModelConfig` (or the cost OpenRouter returns when present). `chat.cost` =
  sum over messages. Fail-safe (never breaks a reply); returns nil on unknown
  model rather than raising.
- A minimal dev-facing surface (log line and/or a tiny per-chat total in the UI
  behind a dev flag) so rotation experiments are legible. No user-facing billing.

**Tests**
- `LLM::Cost.for` computes from tokens + configured price; unknown model → nil, no
  raise; `chat.cost` sums a fixture chat's messages.

**Done:** every assistant message carries tokens + model; cost is derivable per
message and per chat; CI green.

---

## Phase 5 — Tool parity (iterate to the full surface)

**Goal:** now the pipe is proven, fan out the remaining tools to full US-13
parity. Each is a thin adapter over `Current.user.*` / an existing operation, and
ships with a direct tool test. Order by value; each is independently shippable.

**Changes** (one small tool file + test each, `app/models/llm/tools/`)
- Diary: `edit_meal`, `delete_meal`, `add_item` (free text or catalog link →
  snapshot, reusing the Phase-3/M2 `MealItem` logic), `remove_item`.
- Catalog: `list_foods`, `add_food`, `edit_food`, `delete_food` (nullifies items'
  `food_id`, keeps the snapshot — the M2 rule).
- Profile / theory: `read_profile`, `update_profile`, `read_theory` (the three
  closed approaches, read-only, in the user's language).
- Vision: `extract_food_from_photo` — the user attaches a food photo in the chat;
  the tool passes the image to the model (ruby_llm multimodal) and creates/fills a
  `Food` with the extracted values. Delivers the "values are captured, not typed"
  rule (requirements rule 7) through the agent. Guard: extracted values are a
  proposal; deletion/overwrite follows the judgment-based confirmation rule.
- Register each in `LLM::Tools.all`.

**Tests**
- Each tool: direct `Tool.call` (or `execute`) → asserts the effect, scoped to the
  user, honest about missing values, unreachable across users. Vision tool tested
  with a stubbed model response (no real network), asserting the `Food` it builds.

**Done:** US-13 satisfied — the agent does everything the user can do on screen,
on their own data; CI green.

---

## Phase 6 — MCP for external agents *(fast-follow, not required for M4)*

**Goal:** let external agents (Claude Desktop / Cursor / Claude Code) operate the
user's FitMeal data through the **same** tools — the only surface where HTTP +
OAuth appear. Deferred; listed so the earlier phases leave the door open.

**Shape** (not built yet)
- Gems: `mcp` (server) [+ `ruby_llm-mcp` only if we also consume external servers,
  which v1 does not].
- `app/models/llm/mcp_adapter.rb` — wraps a `RubyLLM::Tool` as an `MCP::Tool`
  (description/params → `input_schema`, `execute` → `call`). The same
  `LLM::Tools.all` classes, unchanged.
- `app/controllers/mcp_controller.rb` — `POST /mcp`; OAuth-authenticated
  (Doorkeeper, `mcp_access` scope); sets `Current.user` from the token's user;
  dispatches to the wrapped tools. The internal chat never routes through here.
- OAuth discovery (`.well-known`) + dynamic client registration if we want
  self-registering clients — copy the reference app's spec-complete setup.

**Note:** because tools depend only on `Current.user`, exposing them over MCP is
purely additive — no change to Phases 1–5.

---

## Out of scope for this plan

- **Voice (Milestone 5).** Voice input over the working text agent is isolated at
  the end (requirements §6) so it doesn't block validating the chat.
- **Any chat history UI** (past chats persisted but not surfaced in v1),
  **writable/resumable past chats** + a **cross-day memory layer** (the coherent
  post-v1 upgrade, shipped together — designed-for but not built), multi-thread /
  user-named chats, on-screen daily totals, a billing/credits ledger, role-based
  tool allowlists — none apply to single-tenant v1.

## Execution protocol

- Build **one phase at a time**; show it and get a nod before the next.
- Every phase ends with `bin/rails test && bin/rubocop && bin/brakeman -q` green.
- Tools are tested **directly** (`Tool.call`), the LLM is **stubbed at the
  `chat.complete` seam** (no real network, no VCR), controllers stop at
  **enqueue** — per the CLAUDE.md testing rules (model/operation + integration,
  never system tests, fixtures not factories).
- If a decision changes mid-flight, update `requirements-v1.md` **first**, then
  this plan, then the code. Reword §4 "Conversation" → "Chat" when Phase 1 ships.
