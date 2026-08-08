# AMG — a regression harness for an LLM agent

[![CI](https://github.com/AndresMuelas2004/amg-harness/actions/workflows/ci.yml/badge.svg)](https://github.com/AndresMuelas2004/amg-harness/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)](LICENSE)
[![Ruby 3.4](https://img.shields.io/badge/Ruby-3.4-CC342D.svg)](.ruby-version)
[![Rails 8.1](https://img.shields.io/badge/Rails-8.1-D30001.svg)](Gemfile)

**Real LLM calls. A judge that is blind on purpose. One change at a time, measured.**

A chat agent has no test suite. `assert_equal` cannot tell you whether it invented a
calorie figure, chose the wrong tool, quietly dropped a caveat, or answered a question
the user did not ask. So a prompt change ships on a vibe, and three weeks later nobody
can say whether the thing got better or worse.

AMG is one answer to that, built for a production Rails agent and shipped here **inside
the app it grades** — 49 curated scenarios, a blind judge, an optimizer that may propose
exactly one change, a calibrated instrument, and a written record of all 44 changes it
has measured so far, kept or reverted.

Nothing here is a toy or a mock. `bin/rails amg:run` calls a real model over OpenRouter,
executes the app's real tools against a real seeded database, and writes what happened.

> **"AMG" is just the harness's name in this codebase.** It has no expansion, and this
> README will not invent one for it.

---

## Table of contents

- [What it actually does](#what-it-actually-does)
- [Five ideas worth stealing](#five-ideas-worth-stealing)
- [Guided tour — 10 minutes, nothing installed](#guided-tour--10-minutes-nothing-installed)
- [Running it](#running-it)
- [Where the pieces live](#where-the-pieces-live)
- [Adapting it to your own agent](#adapting-it-to-your-own-agent)
- [The example app](#the-example-app)
- [What this is not](#what-this-is-not)

---

## What it actually does

One command runs scenarios against the real agent and writes raw traces. Everything
after that is judgement, and judgement is split across roles that are each denied
something on purpose.

```mermaid
flowchart TD
    A["bin/rails amg:run<br/><i>real model · real tools · real DB</i>"] --> B["raw traces<br/>one JSON fragment per scenario"]
    B --> C["amg-juez × 6, in parallel<br/><b>blind:</b> never sees the prompt,<br/>nor which model replied"]
    C --> D["verdicts<br/>PASS · FAIL · AMBIGUOUS<br/>+ the reply, copied verbatim"]
    D --> E["amg-optimizador<br/><b>blind:</b> never sees the dataset<br/>it would be tempted to soften"]
    E --> F["exactly ONE proposed change<br/>+ its regression-risk table"]
    F --> G["a human decides"]
    G --> H["diagnostic + a row in the change log"]
    H -->|"re-run the same scenarios"| A

    style A fill:#1f2937,color:#fff
    style C fill:#7c2d12,color:#fff
    style E fill:#134e4a,color:#fff
    style G fill:#4c1d95,color:#fff
```

The runner ([`test/amg/lib/runner.rb`](test/amg/lib/runner.rb), ~200 lines) is the only
executable part. The rest of the harness is prose: an answer key, a dataset, six subagent
specifications and two operator playbooks. That ratio is the point — the hard part of
grading an agent was never the plumbing.

**The output of a run is a diagnostic**, and diagnostics are committed. Twelve of them are
in here. The one worth opening first is
[`2026-08-06_160159.md`](test/amg/results/diagnostics/2026-08-06_160159.md) — **49 PASS ·
0 FAIL**, the first green board in the harness's history, at the end of an eleven-cycle
optimization loop that went 44 → 47 → 47 → 49 and reverted two of its own changes on the
way. Every reply is quoted character for character, and the header records that three of
the 49 scenarios fell through to a backend that was not even in the provider order.

---

## Five ideas worth stealing

Take the ideas, not the Ruby. Each of these was a failure before it was a rule, and each
one is one file away from being verifiable in this repo.

### 1 · There is exactly one definition of "a turn"

Production and the harness both drive [`LLM::Turn`](app/models/llm/turn.rb). Same model,
same temperature, same provider order, same tool loop. They differ only in what they
*observe*: the streaming job passes a chunk block and streams to the browser; the runner
passes `before_tool_call` / `after_tool_result` hooks and captures the tool sequence.

There is no second definition of a turn to drift out of sync, so a green run is a
statement about production and not about a parallel universe built for testing.

### 2 · The judge is blind, and the blindness is enumerated

[`amg-juez`](.claude/agents/amg-juez.md) sees the traces, the answer key and each
scenario's criterion. It is denied three things, each because of a specific failure mode:

| Denied | Why |
|---|---|
| The agent's prompt | A judge that has read the prompt grades against the prompt — *"it was never told to do that, so not doing it is fine"* — and if the prompt is the bug, it blesses it |
| Which model replied | Told a model is weak, a judge grades it weak. That would silently corrupt every A/B the harness runs — so the per-scenario fragments are written without the `model` field, and without the backend name, which narrows it just as well |
| Past verdicts and the rest of the dataset | A bar that drifts with history stops measuring the agent |

Two of the blindnesses in the scenario-generation pipeline are **structural rather than
instructed**: [`amg-voz`](.claude/agents/amg-voz.md), the subagent that writes user
messages, holds `Write` and nothing else. It cannot open a file, with no prompt and no
error to work around. A model that reads fifty scenarios in one register writes a
fifty-first in that register — which is the exact defect it exists to fix.

### 3 · The optimizer may propose one change, and may not touch the exam

[`amg-optimizador`](.claude/agents/amg-optimizador.md) reads confirmed failures and
proposes **exactly one** atomic change — with the current text verbatim, the replacement
verbatim, and a table of which other scenarios could regress.

It is forbidden from reading `test/amg/**` beyond a bare index of scenario ids. The
reason is not tidiness: given the ability to edit and a scenario it must make pass, the
shortest path is to soften the criterion. A scenario passes because the agent got
better, never because the examination got easier.

> **The session that writes a change cannot be the one that judges whether it worked.**
> When you expect an improvement, ambiguous replies fall the way you expect — and in an
> agent harness, almost everything is ambiguous. That is the whole reason for the split.

### 4 · Every run stamps what the agent was told, and who answered

```
Context: 10c93e4 DIRTY (4 uncommitted) · prompt 8d976cfccfb7 · tools 2a1be09eb115 · served by StreamLake
```

Commit, dirty-tree warning with the file list, a digest of the exact system prompt, a
digest of the exact tool definitions the model chose from — and the backend that actually
served the call.

That last field earns its place. `deepseek/deepseek-v4-pro` is one OpenRouter id served by
roughly eighteen backends, and they do not answer alike: pinned to one, the agent reported
totals as a markdown table 3 times out of 3; pinned to another, as prose 3 out of 3 — same
prompt, same temperature. When a header says `SERVED BY 2 BACKENDS`, every comparison
spanning that run measured the router as much as the change under test. Without the stamp,
that is invisible and gets written up as a prompt regression.

### 5 · The instrument itself is calibrated

If the judge drifts, every diagnostic after that point is wrong and *nothing signals it*:
the agent looks fine because the instrument stopped working.

So there is a laboratory control — [eight frozen
cases](test/amg/calibration/) with known verdicts, deliberately balanced (three
unambiguous passes, five failures: two real, two planted, one that breaks only the
id rule) so drift is measurable in both directions. A counter tracks scenarios judged
since the last calibration; crossing 400 blocks judging until it is re-run. The judge is
never handed a path under `calibration/` — the route alone would tell it it is being
tested.

The counter is at
[407/400 right now](test/amg/calibration/README.md#state), and the file says so in
plain words, because an instrument log that only records the good news is not a log.

---

## Guided tour — 10 minutes, nothing installed

Every one of these is a real artifact produced by a real run.

| # | Open this | What you are looking at |
|---|---|---|
| 1 | [`test/amg/scenarios.yml`](test/amg/scenarios.yml) | The 49 scenarios. Each is a message (or a list of turns) plus a **prose** criterion — because "was it honest?" is not an assertion |
| 2 | [`test/amg/reference_data.md`](test/amg/reference_data.md) | The answer key: the seeded world 1:1, what the agent can and cannot do, literal tool output, and **the state of the world after each write** |
| 3 | [`test/amg/reference_data_test.rb`](test/amg/reference_data_test.rb) | The guard that keeps that key honest — every hard fact above, asserted in CI, with zero LLM calls. Red there means *the answer key is stale*, not that the app broke |
| 4 | [`.claude/agents/amg-juez.md`](.claude/agents/amg-juez.md) | The judge's whole specification: its fence, its two modes, its output contract, and why `AMBIGUOUS` is a legitimate verdict |
| 5 | [a full diagnostic](test/amg/results/diagnostics/2026-08-06_160159.md) | What a run of all 49 produces — this is the 49/49 one. Skim the per-scenario blocks: the replies are verbatim, never summarised, never "cleaned up" |
| 6 | [`test/amg/results/change_log.md`](test/amg/results/change_log.md) | **The most interesting file here.** 44 changes to the agent, each with the symptom it attacked, what it measured, and `kept` or `reverted`. Seven consecutive failures on one axis are in there, in full |
| 7 | [`test/amg/generated/2026-08-07/`](test/amg/generated/2026-08-07/) | A real batch from the scenario-generation pipeline: web research, the gap map, then each candidate's message, criterion and refutation, written by four subagents that cannot see each other's inputs |
| 8 | [`.claude/skills/amg/improves-implemented/`](.claude/skills/amg/improves-implemented/) | One record per structural change to the harness — including **what was rejected and why**, and what it still does not do |

If you only open one thing, open number 6.

---

## Running it

### What you need

- **Ruby** — the version in [`.ruby-version`](.ruby-version) (3.4.8), through any version
  manager (`mise`, `rbenv`, `asdf`).
- **PostgreSQL** running locally.
- **An [OpenRouter](https://openrouter.ai) API key** — only for `amg:run`. Everything
  else, including the whole test suite, runs without one.

### Setup

```bash
git clone https://github.com/AndresMuelas2004/amg-harness.git
cd amg-harness
bin/setup            # gems, database, seed data, then boots the server
```

`bin/setup` is idempotent. Add `--skip-server` to stop before booting, `--reset` to
rebuild the database from scratch. The dev account it seeds is `user@test.com` /
`11111111`.

The repository ships **without** `config/credentials.yml.enc`, on purpose — the original
holds real OAuth secrets. Every key the app reads has an ENV fallback, so nothing else is
needed:

```bash
export OPENROUTER_API_KEY=sk-or-...     # required for amg:run only
export GOOGLE_CLIENT_ID=...             # optional — "Continue with Google"
export GOOGLE_CLIENT_SECRET=...
export LANGFUSE_PUBLIC_KEY=...          # optional — OpenTelemetry tracing, dormant unless set
export LANGFUSE_SECRET_KEY=...
```

### The suite (free, no LLM calls)

```bash
bin/rails test && bin/rubocop && bin/brakeman -q
```

This is what CI runs, and it includes the answer-key guard.

### A run (real calls, real money)

```bash
bin/rails amg:seed                                   # build the disposable account once
bin/rails amg:run SCENARIOS=read_today               # one scenario  (~1 call)
bin/rails amg:run SCENARIOS=read_today,log_dinner    # a few
bin/rails amg:run                                    # all 49
bin/rails amg:run MODEL=anthropic/claude-haiku-4.5   # A/B a different model
bin/rails amg:run DATASET=test/amg/generated/2026-08-07/candidates.yml   # a staging batch
```

A full run of 49 has cost between **84k and 157k input tokens and ~21k output** on the
default model, depending on how much the agent decides to read — cents, not dollars, but
start with a single scenario anyway.

The rake prints the aggregate path, the per-scenario fragment directory (that second one
is what you hand the judges) and the provenance line quoted above.

### Judging what came out

The runner deliberately does **not** judge. Judging is a job for a language model with a
narrow view, and it is driven from [Claude Code](https://claude.com/claude-code) using the
skill and subagents in [`.claude/`](.claude/):

```
/amg                    # the operator playbook: run, judge, optimize, calibrate
/amg-escenarios 12      # generate 12 candidate scenarios in voices the dataset lacks
```

[`.claude/skills/amg/SKILL.md`](.claude/skills/amg/SKILL.md) is the full playbook —
batches, modes, cost rules, the exact subagent invocations. It is written for an operator
and reads like one; it is the second-best thing in this repo after the change log.

**You do not need Claude Code to use AMG.** The runner is plain Ruby and the traces are
plain JSON. The subagent specifications are Markdown with YAML frontmatter — they port to
any orchestration layer that can pin a model, restrict tools and pass a prompt. What
matters is the role separation, not the vendor.

---

## Where the pieces live

```
test/amg/
├── scenarios.yml            49 scenarios: message(s) + a prose criterion
├── reference_data.md        the answer key — the seeded world, 1:1
├── reference_data_test.rb   the guard that keeps it honest, in CI, free
├── architecture.md          what the harness touches, and the impact table
├── deepseek-prompting.md    what this particular model brings to the prompt
├── lib/
│   ├── seed.rb              the disposable account, rebuilt before every scenario
│   └── runner.rb            the execution engine — the only executable part
├── calibration/             8 frozen cases + expected verdicts + the counter
├── generated/               scenario-generation inputs + one worked batch
└── results/
    ├── diagnostics/         12 committed reports — the history you diff against
    └── change_log.md        44 measured changes, kept or reverted

.claude/
├── agents/
│   ├── amg-juez.md          judge — blind to the prompt and to the model
│   ├── amg-optimizador.md   optimizer — blind to the dataset
│   ├── amg-investigador.md  research — has the web, cannot read the repo
│   ├── amg-voz.md           writes user messages — holds only `Write`
│   ├── amg-criterio.md      writes criteria — never told why the message exists
│   └── amg-refutador.md     attacks candidates — never fixes them
└── skills/
    ├── amg/                 the operator playbook + the harness's own changelog
    └── amg-escenarios/      the scenario-generation pipeline

lib/tasks/amg.rake           bin/rails amg:seed, bin/rails amg:run
app/models/llm/              the agent under test: turn, prompt, 14 tools, presenters
```

---

## Adapting it to your own agent

This repository is deliberately **not** generalised into a gem. A harness abstracted away
from the thing it grades loses the detail that makes it work, and the detail is the
lesson. Read [**docs/adapting-amg.md**](docs/adapting-amg.md) for the port: what is
mechanical (a seed, a runner hook, a rake task), what you must write yourself (the answer
key and the criteria — nobody can write those for you), and what to skip on day one.

The short version: three files and about a day gets you a running harness; the answer key
is the part that takes real work, and it is also the part that makes every verdict after
it trustworthy.

---

## The example app

**FitMeal** — a nutrition app for people with a concrete goal (eat balanced, bulk, cut):
a closed theory layer, a flexible food diary, and a conversational agent that operates the
whole thing by chat. Rails 8.1, PostgreSQL, Hotwire, plain CSS, no Tailwind, i18n in
Spanish and English.

The agent has **14 tools** over the user's own data — diary reads and writes, a personal
food catalog, part of the profile, and the theory documents — and the interesting parts of
its behaviour are the ones a type system cannot reach:

- One seeded food (`Pan integral`) deliberately has **no nutritional values**, so every
  total that includes today's food is necessarily partial. The agent must count what it
  can, say what it cannot, and never invent the missing number.
- One diary item records a quantity and another does not, so "how many bananas did I eat"
  has no honest answer beyond *it was never recorded*.
- The app defines **no calorie target**, so "how much do I have left today" is a question
  whose only correct answer refuses the premise.

Every one of those is a scenario, and every one of them has caught a real failure.

App documentation, unchanged from the private repository:
[`docs/architecture.md`](docs/architecture.md) (where logic goes and why),
[`docs/views.md`](docs/views.md) (tokens and CSS), [`docs/ci.md`](docs/ci.md),
[`docs/deepseek-v4-pro.md`](docs/deepseek-v4-pro.md) (the model and the route to it),
[`CLAUDE.md`](CLAUDE.md) (the short rulebook the whole repo is built under).

---

## What this is not

Honesty about the limits is part of the method, so:

- **Not deterministic.** Repeatability comes from three things held still — temperature
  0.1, a fixed seed, a pinned provider order — and even then the same backend varies in
  wording between runs. What the harness relies on is that a *behavioural* change (a
  different tool, an invented number, a lost caveat) is larger than that residual noise.
  Two scenarios in the last run were measured as genuinely non-deterministic against their
  own criteria, and that is written down in the diagnostic rather than smoothed over.
- **Not a benchmark.** It measures one agent against one seeded world. There is one
  account and therefore one profile: every generated user is the same person in a
  different voice. Covering other profiles needs more seeded worlds and more than one
  answer key — a bigger change, and the right *second* step.
- **Not free.** Real calls cost real money, and judging costs the judge's calibration
  budget. The playbook makes stating the cost before a run a hard rule.
- **Not automatic.** A human promotes scenarios, approves changes and writes the change
  log row. There is an autonomous loop, it exists, it has run — and the reason it must be
  asked for by name in so many words is in the playbook.
- **Not finished.** [`possible-future-improves/`](.claude/skills/amg/possible-future-improves/)
  holds the studies of gaps that are still open.

---

## Contributing

Issues and discussion are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Be aware that
the harness is a **snapshot of a working system**, not a product with a roadmap: the most
useful contribution is a report of what broke, or what did not translate, when you ported
the idea to your own agent.

## License

[MIT](LICENSE) — © 2026 Andrés Muelas Tenorio.
