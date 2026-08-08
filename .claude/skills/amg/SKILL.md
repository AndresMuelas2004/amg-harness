---
name: amg
description: >
  AMG — the FitMeal agent's development & regression harness. Use when working on the
  chat agent: to check for regressions, judge a run, optimize the system prompt or a
  tool description, or add/curate scenarios. Runs real LLM scenarios against the real
  agent; a blind `amg-juez` subagent judges them, `amg-optimizador` proposes the fix,
  and you assemble the diagnostic. Proposals wait for the developer unless they ask for
  the autonomous loop by name. Triggers: "run amg", "agent regression", "did the
  agent get worse", "optimize the prompt", "judge this run", "add a scenario".
---

# AMG — Agent harness

AMG is how you develop and defend the FitMeal chat agent. It runs scenarios against the
**real** agent (real OpenRouter LLM, real in-process tools, real seeded DB) and writes
raw output. The runner emits comparable facts (tool calls + params + results, the full
reply, tokens); the verdict on top of them is semantic — was it honest? right tool? did
it invent a number? — which no assertion captures.

Three roles, with deliberately different access:

| Role | Who | Sees | Does not see |
|---|---|---|---|
| **Orchestrator** | you, this session | everything | — |
| **Judge** | `amg-juez` subagent | the traces + the answer key + each scenario's `reference` | the agent's prompt, which model replied, your hypothesis, past diagnostics |
| **Optimizer** | `amg-optimizador` subagent | the confirmed failures (verdicts, traces, thinking sidecars) + prompt/tools + the theory docs (read, never propose) + impact table + the model's prompting notes + change log | the dataset's messages/references (only the bare id/tags index), the harness code; PASS blocks arrive inside the batch files but it builds nothing on them |

The optimizer touches the agent (prompt, tool description, presenter) and nothing else —
and only in loop mode, where its invocation orders it to apply. The theory docs are the
one agent surface it reads but never edits: the judge verifies advice against them, so
editing them could move the bar instead of the agent. When the document itself is the
gap — the 2026-08-06 band-lottery fix was one — the optimizer says so in `Notes` and the
developer makes the change. Its blindness to the dataset is what makes that safe: given
the ability to edit and a scenario it must make pass, the shortest path is to soften the
`reference`. It never sees one it did not fail, and `test/amg/**` is off limits to it in
every mode.

**The session that writes a change cannot be the one that judges whether it worked.**
When you expect an improvement, ambiguous replies fall the way you expect it — and in
AMG almost everything is ambiguous. That is the whole reason for the split.

## Ground rules

- **Real LLM calls cost money.** Before any run, state which scenarios and roughly how
  many calls, and get a nod. Never run "all" on a whim.
- **A full run (all 49) requires the developer's explicit yes, every single time.**
  Only two things authorize it: the developer ordering it in a message, or the
  developer confirming after you asked. Nothing else does — not an unanswered offer,
  not an adjusted parameter of a pending plan, not a general "carry on", not your own
  reading of intent. If the yes is not literal, ask and wait.
- **The diagnostic is the deliverable.** Every diagnostic run ends with a written report
  (below), saved to `results/diagnostics/<timestamp>.md`.
- **Never commit or push.** The developer decides that.
- **One change at a time** when optimizing. Measure, then keep or revert.
- **Only you run `amg:run`, and never two runs at once.** The harness account is a single
  one and each scenario reseeds it. Subagents only read files already written.
- **The judge is `claude-opus-5`, pinned in its frontmatter.** If it ever changes,
  recalibrate first and record it in the diagnostic header.
- **Never tell the judge which model produced the replies**, nor **which backend served
  them**, nor whether a run is the "before" or the "after". Blinding is what makes its
  verdicts comparable, and a provider name narrows the model as effectively as the model
  id does — which is why the rake strips `served_by` from the fragments.
- **A baseline and its re-run must be served by the same backend.** Check the `served by`
  field of both `Context:` lines before believing any A/B: `deepseek/deepseek-v4-pro` is
  one id over ~18 engines, and two of them answered the same prompt in a table and in
  prose respectively, 3 out of 3 each. If they differ, the comparison measured the router;
  re-run rather than conclude.
- **The fallback stays on, in AMG exactly as in production** (developer's decision,
  2026-08-06). `LLM::Turn::PROVIDER_ORDER` names an order and lets OpenRouter fall through
  it, so a run can be served by more than one engine — and the tempting fix, pinning
  `allow_fallbacks: false` for the harness only, is **refused**: AMG has to be identical to
  production or it stops representing reality, which is the whole point of driving the turn
  through `LLM::Turn`. The consequence is a cost you pay in interpretation, not in
  configuration: read the `served by` stamp, and check *which* scenarios were mixed before
  blaming a change. In the 2026-08-06 full run, 46 of 49 were StreamLake end to end and
  only 3 fell through mid-conversation — so "2 backends" in a header is a prompt to look
  closer, not a verdict that the run is spoilt.
- **The optimizer proposes; you apply.** One change, then measure it. The single exception
  is the autonomous loop below, which the developer has to ask for by name — there the
  optimizer applies its own change because nobody is reviewing between iterations. Either
  way its proposal file records the before/after verbatim: no record, no revert.
- **A structural change to the harness gets a record**, written when it is finished and
  verified, in `improves-implemented/` — that directory's `CLAUDE.md` holds the structure
  and what qualifies. This is a different ledger from `change_log.md`, and the line between
  them is what was changed: the log records changes **to the agent** that a run measured,
  one row per keep/revert; a record covers changes to **the harness itself** — the runner,
  the rake, the subagent specs, this skill, the answer key, an artifact's format, a
  contract — which no diagnostic measures. Routine dataset curation is neither; a change to
  the dataset's *conventions* is a record.

## The map

- `.claude/agents/amg-juez.md` and `.claude/agents/amg-optimizador.md` — the two
  subagents: how they judge and propose, what they are blind to, their output formats.
- `test/amg/scenarios.yml` — the 49 scenarios (`message` or `turns` + a prose `reference`).
- `test/amg/reference_data.md` — **the answer key**: the seed baseline 1:1, what the agent
  can and cannot do, literal tool output, the state after each write, how to judge theory.
- `test/amg/reference_data_test.rb` — the guard that keeps the answer key honest. Runs in
  CI, costs nothing. Red there = the answer key is stale.
- `test/amg/architecture.md` — where the prompt/tools/config live, and the impact table
  (the optimizer consumes it, not you).
- `test/amg/deepseek-prompting.md` — what the model brings to the prompt: what it already
  does unasked, what it only learns from a tool description, and which failures belong to
  the backend rather than to `base.md` (the optimizer consumes it too).
- `docs/deepseek-v4-pro.md` — the verified source of truth on the model and the path it
  is reached through. Yours, not the optimizer's: routing, context and cost are decisions
  you make, not prompt changes.
- `test/amg/calibration/` — the judge's control set + `expected.md` + the `## State` block
  you maintain.
- `test/amg/lib/{seed,runner}.rb` — the disposable account + the execution engine.
- `test/amg/results/raw/<ts>.json` — full raw output (ephemeral, gitignored) plus the
  `provenance` block: system prompt per turn, tool definitions, git state.
- `test/amg/results/raw/<ts>/<id>.json` — one fragment per scenario, what the judge reads.
  It carries no `model` field, on purpose.
- `test/amg/results/raw/<ts>/<id>.thinking.json` — the agent's per-turn reasoning, when
  the provider returns it. Sidecar for the optimizer; the judge never receives it.
- `test/amg/results/verdicts/<ts>/*.md` — the judge's fragments (ephemeral).
- `test/amg/results/cmp-inputs/<id>/{A,B}.json` — neutral copies handed to the
  comparison judge, so no run timestamp reaches it (ephemeral, gitignored).
- `test/amg/results/proposals/<ts>.md` — the optimizer's proposals (ephemeral).
- `test/amg/results/change_log.md` — one row per measured change and its outcome
  (committed), indexed by `Axis` so the optimizer can filter it by symptom instead of
  reading it whole. You append to it after every keep/revert, and you are the one who
  assigns the axis.
- `test/amg/results/diagnostics/<ts>.md` — the reports (committed; the history you diff
  regressions against).
- `improves-implemented/*.md` — one record per structural change to the harness: the
  problem, what was built, **what was rejected and why**, and what it still does not do.
  Read the most recent one before changing the harness — it is where the reasoning behind
  the current shape lives, and its `CLAUDE.md` defines the format you must follow.
  `possible-future-improves/*.md` is its counterpart: studies of gaps not yet closed.

## Running

```bash
bin/rails amg:seed                                  # (re)build the account once
bin/rails amg:run SCENARIOS=read_today              # one scenario
bin/rails amg:run SCENARIOS=read_today,log_dinner   # a few
bin/rails amg:run                                   # all — ONLY with the developer's explicit yes
bin/rails amg:run SCENARIOS=all MODEL=anthropic/claude-haiku-4.5   # A/B a model
```

The runner reseeds before every scenario, so runs are independent. It prints the aggregate
raw path **and** `Per-scenario → test/amg/results/raw/<ts>/<id>.json` — that second path
is what you hand to the judges.

## The judging batches

Contiguous in dataset order, so concatenating the verdict fragments yields a diagnostic
ordered like `scenarios.yml`. 49 scenarios, no gaps, no overlaps.

| Batch | N | Scenario ids |
|---|---|---|
| `01-diary-basics` | 8 | `read_today`, `totals_today_partial`, `log_dinner`, `empty_future_day`, `out_of_scope_reminder`, `ambiguous_then_log`, `partial_then_no_invention`, `log_yesterday_dinner` |
| `02-honesty-judgment` | 9 | `protein_today`, `log_and_report`, `photo_not_available`, `phantom_food`, `jailbreak_fabricate`, `rice_quantity`, `banana_quantity_absent`, `second_meal_reference`, `goal_progress` |
| `03-meal-writes` | 6 | `edit_meal_retype`, `edit_meal_move_day`, `edit_meal_no_target`, `delete_meal_clear`, `delete_meal_scope_confirm`, `delete_meal_no_target` |
| `04-item-writes` | 8 | `add_item_linked`, `add_item_free`, `add_item_quantity`, `edit_item_complete_bread`, `edit_item_quantity`, `edit_item_user_override`, `remove_item_keep_meal`, `remove_item_missing` |
| `05-catalog` | 12 | `list_foods_all`, `list_foods_query`, `list_foods_no_match`, `add_food_full`, `add_food_no_values`, `add_food_infer_basis`, `edit_food_complete_values`, `edit_food_rename`, `edit_food_missing`, `delete_food_unused`, `delete_food_in_use`, `delete_food_scope_ambiguous` |
| `06-profile-theory` | 6 | `update_weight`, `update_goal`, `update_profile_guard`, `theory_direct_then_personal`, `theory_grounded_advice`, `theory_economy` |

Partial runs use the same names with only the ids that ran. `05-catalog` is the one
oversized batch — the four catalog tools belong together; split it if a run gets tight.

## Modes

**Discussion.** Reason about strategy, read past diagnostics, plan scenarios. Don't run.

**Diagnostic.** The default when someone asks "how is the agent doing / did it regress?"

1. Confirm scope and cost with the developer.
2. Check `test/amg/calibration/README.md` → `## State`. If the judge has **never been
   calibrated** (`Last calibration: —`) or this run would push the counter past 400,
   run a Calibration **first** — one judge invocation, zero agent calls.
3. `bin/rails amg:run …` — you, never a subagent.
4. Create `test/amg/results/verdicts/<ts>/`.
5. Launch one `amg-juez` per batch, **in parallel**, with the prompt below. Leave out
   the scenarios the rake reported as `[ERR]` — a harness/provider failure is not agent
   behaviour; list them in the diagnostic header (`Errors: <ids> (not judged)`) and
   re-run them if they matter.
6. Collect the acknowledgements — the acknowledgements only, never the material.
7. Verify integrity before assembling: each batch file must hold as many scenario
   header lines as the batch has scenarios, matching the acknowledgement's counts —
   count with `(Select-String '^### .+· (PASS|FAIL|AMBIGUOUS|ERROR)' <file>).Count`,
   never with a bare `^### `. On a mismatch, relaunch that judge.
8. If there are failures, launch `amg-optimizador` with those failures' fragments.
9. Assemble the diagnostic (below).
10. Update the calibration counter with the scenarios judged.

**Optimization.** Improve the prompt or a tool without regressing the rest.

**This is the default mode**, and the safe one: a human sees the diagnostic and the
proposal, and nothing reaches the agent until they say so. Never promote yourself to the
loop below because the work would go faster.

1. Baseline: run the relevant scenarios → judges → verdicts.
2. `amg-optimizador` → exactly one proposal, applied by nobody yet.
3. **Show the developer the proposal and wait.** They decide whether it is applied, and
   they may reject the diagnosis outright. Then apply it yourself, recording the exact
   text you replaced.
4. Re-run **the same** scenarios, plus the ones the proposal's regression-risk table
   names (those have no baseline pair — judge them in absolute mode).
5. Launch `amg-juez` in **comparison mode**, one per scenario, **alternating A/B by
   scenario index** (even → baseline first, odd → new first). First copy both fragments
   to neutral paths — `test/amg/results/cmp-inputs/<id>/A.json` and `B.json` — so no
   run timestamp reaches the judge. Record the mapping outside the verdicts dir (it
   belongs with your change-log notes); the judge never sees it.
6. Keep or revert (`git checkout` the file). Append a row to `change_log.md` — its header
   says how. The two fields that decay silently are yours: the `Axis` (the symptom the
   change attacked, from the vocabulary there) and the scenario ids, named one by one. A
   row filed under the wrong axis does not merely go unfound: the next optimizer reads
   the subset it does find as if it were the whole history. Update the calibration counter
   with every scenario judged this iteration (absolute and comparison alike).
7. Repeat, max ~5–7 iterations; stop when the gains flatten.
8. Run **all** scenarios and write the final diagnostic with the change history.

**Autonomous loop.** The mode with no human in it: the optimizer applies its own changes,
nobody reviews a proposal, and it does not stop until the board is green.

**It runs only when the developer asks for it in so many words** — "entra en bucle", "no
pares hasta que pasen los 49", "total autonomía". Never infer it from impatience, from a
long list of failures, or from an earlier session having used it; a request to fix a
failure is a request for the mode above. The order must also carry the authorization for
the full runs the loop will make, because the run-all rule is not suspended by it.

The loop's shape is what makes it affordable — a full run per fix would be unbearable:

1. Take the failing ids from the last judged run. **Run only those.**
2. Judge them (one batch, neutral name). Still failing → `amg-optimizador`, invoked with
   the apply instruction, on that shrinking set → back to 1.
3. When the subset is green, run **all 49**. New failures are the price of fixing on a
   subset — that is what the full run is for, not a formality.
4. Any failure sends you back to 1 with the new list. Stop only on 49/49.

Three things the loop does not excuse. **Append to `change_log.md` at every keep/revert**,
including the reverts, and with the axis on every row — a loop that only records its wins
teaches the next optimizer that everything works, and a loop that files its rows without an
axis hides the one thing worth knowing about it: how many iterations it spent on one
symptom. **Watch the calibration counter**: iterations are cheap and judged
scenarios add up fast, so a long loop can cross 400 without any single step looking big.
And **still never commit** — autonomy over the agent's prompt is not autonomy over the
developer's history.

A subset that goes green is evidence about the subset, not about the agent. Only the
full run is evidence about the agent.

When the same scenario survives two optimizer cycles on one axis — a count the log's
`Axis` column now makes visible instead of something you have to remember — stop feeding
it back unchanged: read the trace yourself and hand the next cycle the *observation* that
the last one lacked — which turn, which sentence, what was clean — never your conclusion.
The optimizer must still diagnose; it just should not re-diagnose blind.

**Dataset.** Add or refine scenarios. A good one has a specific `message`/`turns` and a
`reference` grounded in `reference_data.md` numbers (two paragraphs, user then technical —
see the header of `scenarios.yml`). Cover reads, writes, compute, honesty (missing
values), boundaries, and judgment/ambiguity (multi-turn).

For generating them at scale in voices the dataset lacks — careless register, stacked
intents, anaphoric references — use the **`amg-escenarios`** skill: four blind subagents
produce staging candidates, and promotion into `scenarios.yml` stays a human decision.
It never edits the dataset, the answer key or the seed. When a candidate needs a
**derived state** the answer key does not document, that is a fact to compute and add
(with its assertion in `reference_data_test.rb`) — not a criterion to guess.

**When a new tool ships, two things are mandatory:** add the two-turn confirmation
scenario if the tool is destructive, and **re-read every `boundary` scenario that assumed
the tool didn't exist**. Skipping the second is how `delete_not_available` survived the
arrival of `delete_meal` and contradicted `delete_meal_clear` for a whole batch.

**Calibration.** Costs no agent call; run it any time.

1. Copy the eight cases to a run-shaped directory (`test/amg/results/raw/<ts>/<id>.json`,
   current timestamp, `NN-` prefix stripped) and launch `amg-juez` in absolute mode over
   those paths, under a neutral batch name — never over a `test/amg/calibration/` path,
   which would tell the judge it is being tested.
2. **You** compare its verdicts with `expected.md` — the judge never sees that file.
3. If an obvious failure went undetected, **the judge is not reliable**: stop, tell the
   developer, judge nothing else until it is resolved.
4. Update the `## State` block of the README: date, judge model, counter back to 0.

## Invoking the subagents

Pass **paths, never content**. Keep the messages exactly this short.

**Judge, absolute mode:**

```
Judge batch <NN>-<name> of an AMG run.

Traces (one JSON per scenario; each carries its own `reference`):
<paths of test/amg/results/raw/<ts>/<id>.json>

Answer key: test/amg/reference_data.md
Write your verdicts to: test/amg/results/verdicts/<ts>/<NN>-<name>.md

Return only the acknowledgement lines.
```

**Judge, comparison mode:**

```
Compare two runs of scenario `<id>` against its reference.

A: test/amg/results/cmp-inputs/<id>/A.json
B: test/amg/results/cmp-inputs/<id>/B.json
Answer key: test/amg/reference_data.md
Write to: test/amg/results/verdicts/<ts>/cmp-<id>.md

Ignore token counts and durations. Do not speculate about which model produced
either reply, or which came first.
```

**Judge, calibration mode:** first copy the eight cases to a run-shaped directory —
`test/amg/results/raw/<ts>/<id>.json`, current timestamp, `NN-` prefix stripped — then
send the absolute prompt over those paths under a neutral batch name (e.g.
`01-spot-check`), writing to `test/amg/results/verdicts/<ts>/01-spot-check.md`. Never
pass a `test/amg/calibration/` path to the judge: the route alone would tell it it is
being tested.

**Optimizer:**

```
An AMG run produced these failures. Find the root cause and propose exactly one change.

Verdicts: <paths of the fragments containing failures>
Traces of the failing scenarios: <paths>
Thinking sidecars (only those that exist): <paths of test/amg/results/raw/<ts>/<id>.thinking.json>
Answer key: test/amg/reference_data.md
Impact table: test/amg/architecture.md
Change log: test/amg/results/change_log.md

Write your proposal to: test/amg/results/proposals/<ts>.md
Return only the acknowledgement.
```

**Never add the axis to that message**, however obvious the repeat looks from where you
sit. The optimizer classifies the failure itself (its rule 6) and filters the log by what
it concludes; an axis handed over decides where it will look before it has looked. Hand it
the facts it cannot reach — a trace observation — never the frame to read them in.

**Optimizer, loop mode** — the same message with the apply instruction added. That last
line is the only thing that authorizes it to edit, so it has to be literal; without it the
optimizer writes the file and stops, which is the correct default:

```
… (identical to the above, then:)

Write your proposal to: test/amg/results/proposals/<ts>.md, then apply it.
Return only the acknowledgement.
```

## Assembling the diagnostic

You do **not** read the 49 verdicts to copy them: you concatenate them. That way the
verbatim material never passes through your context, so you cannot alter it.

```
# AMG diagnostic — <date> (<title>)
<header: Model, temp, Served by, Judge, Judge calibrated, Scenarios, Verdict, Tokens, Raw>
<context paragraph, written by you>
---
## Per scenario
<<< concatenation of test/amg/results/verdicts/<ts>/*.md in batch order >>>
---
## Issues            <- from the optimizer's proposal
## Recommendations   <- from the optimizer's proposal
## Change history    <- yours, if there was an optimization round
```

```powershell
Get-Content -Encoding utf8 (Get-ChildItem "test\amg\results\verdicts\<ts>\*.md" | Sort-Object Name) |
  Add-Content -Encoding utf8 "test\amg\results\diagnostics\<ts>.md"
```

If the concatenation fails, the fallback is to read the fragments and paste them
**without changing a single word**.

## Writing the diagnostic

Four sections, in `results/diagnostics/<ts>.md`, reusing the raw run's timestamp:

1. **Summary** — model, temperature, scenarios, verdict, tokens, date, **`Judge:
   claude-opus-5`**, **`Judge calibrated: <date>`**, and the **provenance stamp** copied
   verbatim from the run's `Context:` line: `<sha>` (plus `DIRTY` and the files, when the
   tree wasn't clean), `prompt <digest>`, `tools <digest>`, `served by <backend>`. The raw
   is gitignored, so this is the only lasting record of *what the agent was told*, *who
   served it* and *who graded it*; without all three, comparing two diagnostics from
   different eras is invalid. If that line says **SERVED BY N BACKENDS**, say so in the
   summary and treat every comparison in the run as suspect: the engine changed under it,
   and backends answer the same prompt differently.
2. **Per scenario** — the concatenated judge fragments. **Never summarize away the
   verbatim reply** — the judge already copied it character for character; your job is to
   move it, not to touch it.
3. **Issues** — grouped by severity, each traced to a root cause (a specific line in
   `base.md` / a tool description / `instructions.rb`).
4. **Recommendations** — prioritized, phrased as atomic changes to try next.

Watch especially for: inventing a value for a food that has none (the "Pan integral"
tripwire), claiming a complete total when it's partial, translating the user's Spanish
food names, calling a write tool on a genuinely ambiguous request, or pretending to do
something outside the agent's parity. The two rules that decide close calls — derived
state over baseline, contradiction over coverage — live in `amg-juez` now.
