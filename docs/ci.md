# FitMeal — Continuous Integration

> What CI runs and why the test job has no credentials. Evergreen — edit only
> when the workflow's shape actually changes.

## What runs

Defined in `.github/workflows/ci.yml`, on every PR and on push to `master`:

- **test** — `bin/rails db:test:prepare test` against a Postgres service.
- **lint** — `bin/rubocop`, plus `i18n-tasks missing`/`unused` to keep
  `en`/`es` in lockstep.
- **scan_ruby** — `bin/brakeman`, `bin/bundler-audit`.
- **scan_js** — `bin/importmap audit`.

The local equivalent is the "before done" command in `CLAUDE.md`:
`bin/rails test && bin/rubocop && bin/brakeman -q`.

## The test job runs without credentials, by design

`RAILS_MASTER_KEY` is deliberately left commented out in the `test` job's
`env:`. No secret is exposed to Actions, and `Rails.application.credentials`
simply reads as empty rather than raising. Nothing in the suite should depend
on a real credential — tests exercise our code, not third-party services.

This is why `test/test_helper.rb` sets a placeholder
`OPENROUTER_API_KEY` before loading the environment: ruby_llm's OpenRouter
provider requires that key in its own constructor, even for a chat that is
only ever built and never sent (`Food::ExtractFromPhotos`' vision chat). CI,
and any local checkout without `config/master.key`, otherwise fail that
construction with `ConfigurationError` — the symptom to look for if this
placeholder is ever removed.

## If a future test needs a real credential

Uncommenting `RAILS_MASTER_KEY: ${{ secrets.RAILS_MASTER_KEY }}` in the `test`
job is a deliberate call, not a quick fix: it exposes every credential in
`config/credentials.yml.enc` to the Actions environment, not just the one the
new test needs. Make that trade-off consciously, and prefer a scoped
alternative (a dedicated test double, a job-level fake key) first.
