# Contributing

Thanks for looking. Read this first — the shape of the project decides what is useful here.

## What this repository is

A **snapshot of a working system**: FitMeal (a Rails 8 nutrition app with a conversational
agent) and AMG, the harness that grades that agent. It is published so the harness can be
read, copied and argued with. It is not a product with a roadmap, and it is deliberately
not generalised into a library.

That makes some contributions much more valuable than others.

## Most useful

1. **A report of what did not translate.** You ported the idea to your own agent and
   something broke, or an assumption here turned out to be FitMeal-specific. Open an issue
   describing it — that is the feedback this repo cannot generate on its own.
2. **An attack on the reasoning.** The design documents state *why* each rule exists, which
   makes them falsifiable. If a blindness is theatre, if a rule costs more than it saves, or
   if a claim in the README is not supported by the artifacts in `test/amg/results/`, say so
   with the file and the line.
3. **Documentation fixes** — broken links, stale counts, instructions that fail on a clean
   clone. Always welcome, no discussion needed.

## Not a good fit

- **Turning AMG into a gem.** Abstracting the harness away from the agent it grades removes
  the detail that makes it work, and the detail is the point. Fork it instead.
- **New product features for FitMeal.** The app is here as the specimen, not as something
  being developed in the open.
- **Changes to `test/amg/results/`.** Diagnostics and the change log are a historical
  record. Correcting a typo is fine; rewriting what a run measured is not.

## If you do open a pull request

The repository's own rules apply — they are in [`CLAUDE.md`](CLAUDE.md), and they are short:

- `bin/rails test && bin/rubocop && bin/brakeman -q` green. This is exactly what CI runs.
- User-facing strings go through `t()`, in both `es` and `en`.
- Everything ships with tests. Minitest and fixtures, no factories, no system/browser tests.
- Controllers orchestrate and never compute; domain logic lives in models and operations.
- Plain CSS, tokens first.

A change to the harness itself (the runner, a subagent specification, the answer key, an
artifact's format) also gets a record in
[`.claude/skills/amg/improves-implemented/`](.claude/skills/amg/improves-implemented/) —
the problem, what was built, **what was rejected and why**, and what it still does not do.
That directory's `CLAUDE.md` defines the format.

## Running the harness costs money

`bin/rails amg:run` makes real calls to a real model. Never open a pull request whose
verification requires someone else to pay for a full run of 49 scenarios; name the
scenarios you ran and quote what came back.

## License

By contributing you agree that your contribution is licensed under the [MIT
License](LICENSE).
