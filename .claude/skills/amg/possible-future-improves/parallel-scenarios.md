# Idea — running AMG scenarios in parallel

**Status:** not implemented, not scheduled. Written 2026-08-04 from a design
discussion. Numbers below are measured, not estimated.

## The problem

`amg:run` executes scenarios strictly one after another:

```ruby
results: @scenarios.map { |scenario| run_scenario(scenario) }   # runner.rb:26
```

A full 49-scenario run takes **10.2 min** on `deepseek/deepseek-v4-pro`
(6.4 min on `openai/gpt-5.6-luna`). Nothing about a scenario *logically*
depends on another one — each reseeds first — so the wall clock is pure
serialization cost.

## Why it can't just be parallelised today

Every scenario starts with `AMG::Seed.run`, which wipes and rebuilds the state
of **one shared account** (`amg@harness.test`):

```ruby
user.chats.destroy_all
user.meal_entries.destroy_all
user.foods.destroy_all
```

The reseed grants independence **in time, not in space**: there is one world
reused 49 times in sequence, not 49 isolated worlds. Two scenarios running at
once means one wipes the other's database mid-flight.

This is not hypothetical. On 2026-07-27 a botched shell command launched two
concurrent `amg:run` processes and three scenarios died with
`PG::ForeignKeyViolation … messages.chat_id not present in chats` (see
`test/amg/results/diagnostics/2026-07-28_130430.md`, "Harness finding"). The
rule that came out of it — *never run two AMG processes at once* — is a
consequence of the single-account design, not an app bug.

So: parallelism requires **one world per executor**. That is the whole idea.

## What parallelism would actually buy

Simulated over the real per-scenario durations of `2026-08-03_124242.json`
(49 scenarios, 612 s total, longest scenario `update_profile_guard` at 31.5 s),
with optimal longest-processing-time assignment:

| Lanes | Time | Gain vs. previous | Speedup | Efficiency |
|---:|---:|---:|---:|---:|
| 1 | 612 s (10.2 min) | — | 1.0× | 100 % |
| 2 | 308 s | −304 s | 2.0× | 99 % |
| 5 | 124 s | −83 s | 4.9× | 99 % |
| 10 | 65 s | −14 s | 9.5× | 95 % |
| 20 | 32 s | −11 s | 19.0× | 95 % |
| 25 | 31 s | −1 s | 19.5× | 78 % |
| 49 | 31 s | −0 s | 19.5× | 40 % |

**The ceiling is the slowest single scenario, not the worker count.** No
schedule can finish before `update_profile_guard` (31.5 s, four tool calls:
`read_theory` ×3 + `list_day`) does. Saturation sits at 612 / 31.5 ≈ **20
lanes**; past that every extra worker is cost with no return.

The sweet spot is **5 lanes**: 8 minutes saved at 99 % efficiency. 10 lanes buys
one more minute; 20 buys 33 s more; 49 buys nothing.

## Option A — N disposable users, one per worker (recommended)

Give each lane its own harness account. Lanes reseed independently because
`destroy_all` is already scoped by `user.`.

```
worker 1 (amg1@harness.test) ── sc.1 ─ sc.6 ─ sc.11 …
worker 2 (amg2@harness.test) ── sc.2 ─ sc.7 ─ sc.12 …
worker 3 (amg3@harness.test) ── sc.3 ─ sc.8 ─ sc.13 …
```

Within a lane, the reseed-between-scenarios guarantee is unchanged. Across
lanes there is no contact.

**Changes needed**

1. `seed.rb`: `EMAIL` stops being a constant and becomes a parameter
   (`AMG::Seed.run(slot: 1)` → `amg1@harness.test`). Everything else in the
   seed already scopes through `user.`.
2. `runner.rb`: `@scenarios.map` becomes a bounded worker pool; each thread
   sets its own `Current.user` (`ActiveSupport::CurrentAttributes` is
   thread-isolated, so this is safe) and pulls the next scenario off a queue.
3. Results must be **collected and re-sorted by scenario id** before
   serialization, or raw files stop being diffable against earlier runs.
4. `WORKERS` env var, defaulting to **1** so today's behaviour is the default
   and parallelism is opt-in: `bin/rails amg:run WORKERS=5`.
5. DB pool: `config/database.yml` uses `max_connections: RAILS_MAX_THREADS || 5`.
   Above ~5 lanes the pool must be raised or threads will queue for connections.

**Trade-off:** cheapest to build, isolation is logical (by `user_id`) rather
than physical. A bug that ignores user scoping in a tool would leak across
lanes — and AMG would be the last place you'd want to discover that, since
it would look like an agent failure.

### A′ — one user per scenario (49 accounts)

Same mechanism, finer granularity: `amg-read_today@harness.test`, etc. Buys
nothing over per-worker accounts (lanes already reseed between scenarios) and
leaves 49 stale rows around. Only worth it if scenarios ever needed to run in
truly arbitrary order with no reseed at all.

## Option B — N databases, one process each (already half-supported)

`config/database.yml` already resolves the database name through an env var:

```erb
db_suffix = ENV.fetch("FITMEAL_DB_SUFFIX") { worktree ? "_#{worktree.downcase}" : "" }
```

So this works **without touching a line of Ruby**:

```
FITMEAL_DB_SUFFIX=_amg1 bin/rails amg:run SCENARIOS=read_today,log_dinner,…
FITMEAL_DB_SUFFIX=_amg2 bin/rails amg:run SCENARIOS=phantom_food,rice_quantity,…
```

Two processes, two Postgres databases, zero interference — physical isolation.

**Costs:** each database must be created and migrated first (`db:prepare` with
the suffix); scenarios are split **by hand** via `SCENARIOS=`; and each process
writes its own raw JSON, so the results need merging before they can be judged
as one run.

Useful today as a manual escape hatch (e.g. A/B-ing two models simultaneously
without them colliding). Not a good permanent answer.

## Comparison

| | A — N users (threads) | B — N databases (processes) |
|---|---|---|
| Code changes | `seed.rb` + `runner.rb` + rake | none (already supported) |
| Isolation | logical (`user_id` scoping) | physical |
| Startup cost | none | create + migrate each DB |
| Scenario distribution | automatic | manual, via `SCENARIOS=` |
| Raw output | one file | one per process, needs merging |
| Fit | the real fix | manual escape hatch |

## What this does NOT solve

- **Cost is identical.** Same scenarios, same tokens. Parallelism buys wall
  clock only — roughly 8 minutes on a full run.
- **Rate limits are the real practical ceiling.** 5 lanes means bursts of ~15
  concurrent requests to OpenRouter (49 scenarios produced 151 LLM calls in the
  measured run: 56 user turns + 95 tool-call round trips). A 429 is recorded as
  `status: "error"` and reads like an agent failure when it isn't. **Measure
  this before choosing a default `WORKERS` value.**
- **Judging stays the bottleneck.** Reading 49 replies and writing the
  diagnostic takes far longer than 10 minutes. Optimising the run is optimising
  the cheap half of the loop.
- **Determinism is unaffected** — the model never sees the concurrency — but if
  the pool ever changed *which* scenarios run, comparability would break.

## Open questions before implementing

1. What are the actual OpenRouter rate limits for this account, and how many
   concurrent turns trigger a 429?
2. Should a lane retry a 429 (with backoff) instead of recording an error? That
   is arguably worth doing even in the current sequential runner.
3. Is 8 minutes per full run actually painful enough to justify the complexity?
   During optimisation the answer is usually `SCENARIOS=a,b,c` (3 scenarios,
   ~40 s) rather than a full run — which is already the cheap path.

## Verdict

If it gets built: **Option A, `WORKERS` env var, default 1, sweet spot 5**, with
a 429 retry in place first. Do not go past ~10 lanes — the numbers say there is
nothing there.

If it doesn't get built, that is a defensible call too. The sequential `map` is
40 characters of code with no failure modes, and the run happens a few times a
day.
