# FitMeal

A nutrition app for people with a concrete goal (eat balanced, bulk, or cut): a
closed theory layer, a flexible meal diary, and a conversational agent — all
operable by voice and chat. Rails 8, PostgreSQL, Hotwire, plain CSS.

## Requirements

- **Ruby** — the exact version is in `.ruby-version` (currently 3.4.8). You install
  it through a Ruby version manager; if you don't have one yet, install one first
  (common choices are `mise`, `rbenv` or `asdf` — any works, pick whichever). Once
  set up it reads `.ruby-version` and puts you on the right Ruby automatically;
  `bundler` then comes with Ruby.
- **PostgreSQL** running locally.

## Getting started

```bash
bin/setup
```

`bin/setup` installs gems, prepares the database, seeds it, and boots the server.
It is idempotent — run it again any time. Re-seed from scratch with
`bin/setup --reset`.

Then open http://localhost:3000 and sign in with the seeded account:

- **Email:** `user@test.com`
- **Password:** `11111111`

(The seed also creates a few foods and a day of meals so there is something to
see. See `db/seeds.rb`.)

To just run the server later: `bin/dev`.

## The master key

The encrypted credentials (`config/credentials.yml.enc`) hold the Google OAuth
keys and are decrypted with a master key that is **not** in git. Ask Mario for it
and save it as `config/master.key` (just the value, one line). Without it the app
still runs, but "Continue with Google" won't work — email/password does.

## Tests & checks

```bash
bin/rails test && bin/rubocop && bin/brakeman -q
```

This is what CI runs; keep it green before considering anything done.

## Where to look next

- `CLAUDE.md` — the short rulebook.
- `docs/architecture.md` — where logic lives and the conventions we follow.
- `docs/views.md` — how to build screens (tokens, CSS, reusable components).
- `docs/requirements-v1.md` — product scope for v1.
