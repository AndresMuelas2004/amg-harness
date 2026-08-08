# AMG architecture — what the harness touches

AMG runs the **real** agent. Nothing here is mocked; the only test-only code is the
runner, the seed, the result serialization and the answer-key guard. Everything the
model actually exercises is production code, so a green run means production behaves.

## The seam

Both production and AMG drive one shared object — **`LLM::Turn`**
(`app/models/llm/turn.rb`). It defines *what a turn is*: model, temperature (0.1),
provider order, instructions, tools, and the `complete` tool-loop. Callers differ
only in what they observe:

- **`LLM::ChatStreamJob`** passes a chunk block → streams to the browser.
- **`AMG::Runner`** passes `before_tool_call` / `after_tool_result` hooks → captures
  the tool sequence for the diagnostic.

This is why AMG can't drift from production: there is no second definition of a turn.

## Flow of one scenario

```
AMG::Seed.run                 # reset the disposable account to the documented baseline
Current.user = user           # act as the harness user (no session, like the Job)
chat = user.chats.create!     # a fresh controlled chat (baseline wiped it first)
for each turn:
  remember system prompt      # rendered base.md + live context, deduped by digest
  chat.create_user_message    # same helper the real controller uses
  LLM::Turn.call(chat, …)     # REAL LLM + REAL in-process tools over Current.user
  capture tool calls + reply
write raw JSON                 # results/raw/<ts>.json  (ephemeral)
```

The run header also carries a `provenance` block — tool definitions and git state,
captured once before the first scenario — plus `served_by`, collected per message
as the run goes. Together they answer the question a diagnostic cannot answer from
memory months later: *which* prompt and *which* tool descriptions produced these
answers, was the tree clean when they did, and **which engine actually replied**.

That last one is not bookkeeping. `deepseek/deepseek-v4-pro` is an OpenRouter id
served by ~18 backends, and they do not answer alike: pinned to StreamLake the
agent reported totals as a markdown table 3 times out of 3, pinned to Parasail as
prose 3 out of 3, on the same prompt at the same temperature (2026-08-06). Left
alone the router also switches mid-burst. `LLM::Turn::PROVIDER_ORDER` names the
preferred engine and keeps fallbacks on; `served_by` is what turns a fallback from
a silent swap into a line in the diagnostic header. **Two names there mean any
before/after comparison spanning the run measured the router too.**

## The judging cycle

One run is orchestrated by the session that holds the `amg` skill, but it is not the one
that judges it. Judging and proposing run in two subagents with deliberately different
access: `amg-juez` (`.claude/agents/amg-juez.md`) and `amg-optimizador`
(`.claude/agents/amg-optimizador.md`).

```
bin/rails amg:run                      # the orchestrator, and only it
  ├─ results/raw/<ts>.json             # the whole run
  └─ results/raw/<ts>/<id>.json        # one fragment per scenario, no `model` field
       │
       ▼
  amg-juez × ~6, in parallel           # one per batch of ~8 scenarios
       ├─ writes results/verdicts/<ts>/<NN>-<batch>.md   (verdict + verbatim replies)
       └─ returns an acknowledgement: counts, one line per FAIL / AMBIGUOUS
       │
       ▼
  amg-optimizador                      # only if there are failures
       ├─ reads the failing verdicts and traces, the impact table, the change log
       ├─ writes results/proposals/<ts>.md — exactly one proposed change
       └─ returns an acknowledgement: the file, the target, the regression risk
       │
       ▼
  orchestrator: concatenate the verdict fragments under `## Per scenario`
       └─ results/diagnostics/<ts>.md
```

Subagents persist their output and return only an acknowledgement. The verbatim replies
therefore pass through one context, not two — the orchestrator assembles the diagnostic
without ever holding the material it must not summarise.

## Why the judge is blind

`amg-juez` sees the traces, each scenario's `reference` and the answer key. It never sees
`app/models/llm/**`, the previous diagnostics, or which model produced the replies. Three
reasons, each a failure mode we have to design out:

- **Circularity with the prompt.** A judge that has read `base.md` starts judging against
  the prompt instead of against the reference — *"the prompt does not demand that, so not
  doing it is acceptable"* — and if the prompt is what is wrong, it blesses it.
- **Self-evaluation bias.** The session that wrote a change expects it to have worked, and
  ambiguous replies fall on the expected side. In AMG almost everything is ambiguous. The
  judge is never told which model produced a reply, nor which of a paired comparison is
  the "before": the fragments omit the `model` field, and the orchestrator alternates A/B
  order between scenarios so positional bias cancels instead of accumulating.
- **Bar drift between sessions.** When "the main session" judged, the bar moved with
  whatever context that session happened to carry. A fixed agent, on a fixed model
  (`claude-opus-5`, pinned in the frontmatter), checked against `calibration/`, is what
  makes two diagnostics from different months comparable.

## Subagents never execute anything

`amg-juez` holds `Read, Grep, Glob, Write`; `amg-optimizador` those plus `Edit` — the
minimum the autonomous loop needs when it orders it to apply its own proposal. Neither
holds a shell, on purpose.
Only the orchestrator runs `bin/rails amg:run`, and never two runs at once: the harness
has a **single** disposable account, so a second run reseeds the database underneath the
conversation the first one still has in flight and destroys it
(`PG::ForeignKeyViolation`, 2026-07-27). Subagents read files that are already written.

## What is ephemeral and what is committed

| Path | Lifetime |
|---|---|
| `results/raw/<ts>.json`, `results/raw/<ts>/<id>.json`, `results/raw/<ts>/<id>.thinking.json` | ephemeral, gitignored — regenerated by the next run |
| `results/cmp-inputs/<id>/{A,B}.json` | ephemeral, gitignored — neutral copies for the comparison judge |
| `results/verdicts/<ts>/*.md` | ephemeral, gitignored — working fragments; they survive inside the diagnostic |
| `results/proposals/<ts>.md` | ephemeral, gitignored — the outcome is recorded in the change log |
| `results/diagnostics/<ts>.md` | committed — the deliverable of a run |
| `results/change_log.md` | committed — one row per measured change; the optimizer reads it before proposing |
| `calibration/` | committed — the frozen control set, its expected verdicts and the judge's calibration state |
| `generated/<ts>/` | ephemeral, gitignored — a staging batch of candidate scenarios |
| `generated/{seeded-world,axes}.md` | committed — hand-written inputs to scenario generation |

The verdict fragments are ephemeral but not disposable: they are the only permanent copy
of what the agent said, which is why they are concatenated verbatim into the diagnostic
before the next run overwrites the raw output.

## Staging datasets

`amg:run` takes `DATASET=<path>` and defaults to `test/amg/scenarios.yml`. It exists for
one caller: the `amg-escenarios` skill, whose candidates run through the same engine as
the curated set — same seed, same tools, same judging — **without being in it**. Promotion
into `scenarios.yml` stays a human decision, and a scenario earns it by catching a real
failure.

The chosen path is echoed on screen when it is *not* the curated set, and stored in the
run aggregate as `dataset`. Like `model`, it is a run-level key, so the per-scenario
fragments the judge reads are born without it.

## Files to change during optimization (ranked by impact)

| Want to change… | Edit |
|---|---|
| The agent's identity / principles / judgment | `app/models/llm/prompts/base.md` |
| The live context (date, name, goal, profile) | `app/models/llm/instructions.rb` |
| A tool's description or params (how the model picks/uses it) | `app/models/llm/tools/<tool>.rb` |
| How a resource renders in tool responses (one format per resource) | `app/models/llm/presenters/<resource>.rb` |
| Which tools exist | `app/models/llm/tools.rb` (`LLM::Tools.all`) |
| Model rotation / default | `app/models/llm/model_config.rb` |
| Temperature | `LLM::Turn::DEFAULT_TEMPERATURE` |
| Which backend serves the model | `LLM::Turn::PROVIDER_ORDER` |

The optimization loop changes **one** of these at a time, re-runs the affected
scenarios, and keeps or reverts based on the diagnostic.

This table is now read by `amg-optimizador`: it is the ranking it follows when choosing
where to put its single proposed change. Reordering a row, or adding one, changes what
the optimizer proposes.

## The answer key

`reference_data.md` documents the seed 1:1 — it is the ground truth the judge reads.
Keep it in lockstep with `test/amg/lib/seed.rb`.

`reference_data_test.rb` enforces that lockstep on every `bin/rails test`, with no LLM
call: the profile, the catalog, the diary, the **literal** output of `list_day` /
`day_totals` / `list_foods`, the derived states after each write, the 14-tool surface
and the theory bands the answer key quotes. It cannot check the prose (the judging
criteria are judgment), but it makes a silent drift impossible — **red there means the
answer key is stale, not that the app is broken.**

The 2026-07-28 id-leak measurement (1 in ~60 replies) was taken on
`deepseek/deepseek-v4-pro`. The answer key cites it as "the default model" on purpose:
the judge reads that file in full, and a model id there would leak exactly what its
blinding withholds.

## Deliberately out of scope

No MCP, no OAuth, no roles, no multi-tenant seed, no VCR/cassettes — none exist in
FitMeal. Tools run in-process over `Current.user`; repeatability comes from three
things held still, not two — temperature 0.1, the fixed seed, and the provider order
— and even then it is repeatability, not determinism: the same backend at
temperature 0.1 still varies in wording between runs. What the harness relies on is
that a *behavioural* change (a different tool, an invented number, a lost caveat) is
larger than that residual noise. Cost is not yet computed (plan Phase 4); the runner
reports raw token counts.
