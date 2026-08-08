# FitMeal

## Start here
- `docs/architecture.md` — how we build here (where logic goes, conventions, the
  *why*). Read it before your first change.
- `docs/views.md` — how we build screens (tokens, CSS map, reusable components).
  Read it before building or changing a screen.
- `.claude/skills/amg/SKILL.md` — AMG, the chat agent's development and regression
  harness. Read it before touching `app/models/llm/**`; never run `amg:run` without
  the developer's explicit yes (real LLM calls cost money).

## Non-negotiables
- `bin/rails test && bin/rubocop && bin/brakeman -q` green before "done" — this is CI.
- User-facing strings ALWAYS via `t()`. Locales `en` + `es`, default `es`.
  Snake_case keys, double quotes.
- Everything ships with tests: model/operation + controller integration (jobs and
  mailers when they exist). NEVER system/browser tests.
- One scenario per test, no conditionals. Minitest + fixtures, no factories.
  Integration tests assert against `I18n.t(...)`.
- Controllers orchestrate, never compute. Domain logic in models/operations
  (`app/models/<model>/<operation>.rb`, `extend Callable`). No `app/services`,
  no `app/middleware`.
- Ownership always scoped through `Current.user` (e.g. `Current.user.foods.find`).
- Plain CSS only, tokens-first (no Tailwind/frameworks). No multi-tenancy
  (a decision, not a TODO).
