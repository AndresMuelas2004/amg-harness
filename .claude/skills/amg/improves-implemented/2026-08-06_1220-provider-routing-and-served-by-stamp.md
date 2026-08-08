# Improvement — the engine on the record (provider order + served-by stamp)

**Date:** 2026-08-06, 12:20 CEST
**Scope:** `app/models/llm/turn.rb`, `test/amg/lib/runner.rb`, `lib/tasks/amg.rake`,
`test/amg/architecture.md`, `test/amg/deepseek-prompting.md` (new),
`.claude/skills/amg/SKILL.md`, `.claude/agents/amg-optimizador.md`,
`test/models/llm/turn_test.rb`, `test/jobs/llm/chat_stream_job_test.rb`,
`docs/deepseek-v4-pro.md` (new)
**Status:** implemented, CI green (393 tests / 1208 assertions, rubocop 183 files
clean, brakeman 0 warnings)
**Branch:** `amg-answer-key` (nothing committed — the developer decides)
**Closes:** gap 6 of `possible-future-improves/trace-completeness.md` — **reversing
that document's own verdict**, see "Decisions" 6

## Where this comes from

A study of the model's official documentation had been written without ever contrasting
it against the live endpoint. It was verified: all 16 sources exist and **every citation
is faithful**. The defect was inferential — it read DeepSeek's *native API* documentation
as describing FitMeal, whose path is
`LLM::Turn → ruby_llm 1.16 → OpenRouter → one of ~18 backends`.

Three of its four headline alarms dissolved at that boundary (temperature being silently
ignored: refuted; the `reasoning_content` 400: already satisfied by `ruby_llm`, twice
over; `tools` on every request: already satisfied). The finding it buried in a secondary
paragraph — routing — turned out to be the one that touches the harness.

Roughly 100 real calls were spent verifying this, across three probes. Three of the first
pass's inferences had to be **withdrawn** once controls were added — one of them a
retraction that had wrongly talked this very finding down, which is why the problem
statement below leads with the control rather than with the first result.

## The problem

`architecture.md` stated the basis for comparability as *"determinism comes from
temperature 0.1 + the fixed seed"*. That holds the sampling still and the world still.
It does not hold the **engine** still. `deepseek/deepseek-v4-pro` is an OpenRouter id
served by ~18 backends differing in quantization (unquantized, fp8, **fp4**), context
window and output cap.

Measured 2026-08-06:

| Question | Result |
|---|---|
| Candidate endpoints for this account | **17** — DeepSeek's own excluded by an account-level policy |
| With `tools`, which backend served | StreamLake **27/27**, across two separate windows |
| Without `tools`, 16 identical calls | 9 → GMICloud, then 7 → StreamLake — **switched mid-burst** |
| Pinned to StreamLake, daily-totals reply | markdown table, **3/3** |
| Pinned to Parasail, same prompt and temperature | prose, **3/3** |

The last two rows are the ones that bite. A baseline and its re-run can be served by
different engines and differ in shape for that reason alone — and the comparison judge is
asked point-blank for `Material: yes | no`. Nothing in any artifact recorded which engine
answered, so that confound was not merely possible but **undetectable**.

The first pass got this wrong in the reassuring direction: seeing StreamLake 16/16 it
concluded routing was concentrated and downgraded the alarm. The no-tools control
demolished that — the router switches mid-burst when it wants to. The alarm was right.

## What was implemented

**1 · The engine is named.** `LLM::Turn::PROVIDER_ORDER = %w[streamlake parasail]`, sent
as `provider: { order: … }`. Both StreamLake and Parasail were verified working against
the real 14-tool schema. Fallbacks are left **on** (see Decisions 1).

**2 · The engine is recorded.** `LLM::Turn::METADATA_HEADER` sends
`X-OpenRouter-Metadata: enabled`, which makes OpenRouter return `openrouter_metadata`.
`AMG::Runner#provider_of` reads the selected backend out of `message.raw&.body` via a new
`after_message` callback, registered once per scenario alongside the existing two. It
tolerates a nil `raw`: a tool-loop produces messages with no HTTP response of their own.

**3 · It reaches the artifact that survives.** Each scenario carries `served_by`; the run
carries the distinct union. `amg:run` prints it on the `Context:` line, and `SKILL.md`
now requires it in every diagnostic Summary. When more than one backend served a run the
line **shouts**: `SERVED BY N BACKENDS (…) — comparisons across this run are not
like-for-like`.

**4 · The judge stays blind.** The rake deletes `served_by` from the per-scenario
fragment, exactly as it already does for `thinking` and the run-level `model`. A provider
name narrows the model as effectively as the id would. Verified on a real one-scenario
run: present in the aggregate at both levels, absent from the fragment.

**5 · The claim was corrected where it was made.** `architecture.md` no longer promises
determinism from two variables. It now says repeatability from three held still —
temperature, seed and provider order — and states plainly that even then the same backend
varies in wording between runs; what the harness relies on is that a *behavioural* change
is larger than that residual noise. The impact table gains a row
(`LLM::Turn::PROVIDER_ORDER`), and `SKILL.md` gains two ground rules: never tell the judge
the backend, and **a baseline and its re-run must share one**.

**6 · The optimizer learns the model.** New `test/amg/deepseek-prompting.md`, wired into
`amg-optimizador.md`'s reading list and the skill's map. It holds only what a prompt
change can act on: that the model already reasons in full before any tool call (so
instructing procedure is waste — the same conclusion its Hard rule 7 reaches from another
direction), that tool descriptions are the entire interface at selection time, that
reasoning is retained for every prior turn when tools are present, that the stable half of
the prompt must stay first for prefix caching, and — the protective one — **that a wobble
in output *shape* may belong to the backend, not to `base.md`**, so check the `served by`
stamp before diagnosing. Hard rule 2 now also sends provider order and reasoning effort to
`Notes`.

## Decisions taken, and what was rejected

**1. `order` with fallbacks on, not `only` with fallbacks off.** The first draft of this
change proposed hard pinning. It was wrong: since backends answer differently, a hard pin
turns a provider outage into an agent outage. The risk worth refusing is a **silent** swap,
not a swap — so fallbacks stay and the stamp makes any substitution loud. *Rejected:
`only` + `allow_fallbacks: false`.*

**2. Pinned in `LLM::Turn`, i.e. in production too.** *Rejected: pinning only in the
harness.* AMG's founding property is that there is no second definition of a turn; a
harness-only pin would mean measuring an engine users never receive. If a setting is wrong
for production it is wrong here.

**3. No `ignore` list.** DeepInfra's 16,384-token output cap is a real hazard on paper and
Novita's parameter handling is reportedly loose. Neither is in `PROVIDER_ORDER`, but a
fallback could still reach them. *Rejected: adding `ignore: [deepinfra, novita]`* —
speculative configuration against unmeasured risk (all three DeepInfra probes returned
429, so the cap was never verified). The stamp makes it visible if it ever happens, which
is the cheaper and more honest guard.

**4. `served_by` is stripped from the judge's fragment.** *Rejected: leaving it in.* The
blinding rationale for `model` applies unchanged to a backend name.

**5. The optimizer gets a narrow extract, not the study.** *Rejected: handing it the full
document* — most of it (routing, context, cost, structured output) sits outside its Hard
rule 2 mandate, and loading material it must not act on invites proposals it must not
make. *Rejected too: a forked skill it queries on demand* — progressive disclosure fails
when the consumer cannot formulate the query, and a subagent that does not yet know the
model's quirks cannot know to ask about them. It needs the frame before it knows it needs
it, so the frame is small and always loaded.

**6. Gap 6 is closed in the runner, reversing this harness's own recorded verdict.**
`trace-completeness.md` classified "the model that actually answered" as class **C — not
obtainable reliably from the runner**, and its Verdict said to leave it to the OTel/
Langfuse trace: *"just remember it exists the day a verdict depends on … which provider
actually served the call."* That day arrived, and the reasoning behind the deferral did
not survive it. Two reasons: (a) the assessment predates the router-metadata mechanism —
this costs one request header and four lines, not the HTTP-client wrapping the document
feared; (b) more importantly, **a Langfuse span is out of band**. The raw is gitignored
and the diagnostic is the committed artifact, so a trace in another system does not help
whoever reads a diagnostic in six months. That is precisely the argument that put the
provenance stamp in the diagnostic rather than only in the raw (2026-08-04, decision 1),
and it applies identically here.

**7. No prompt or tool-description change.** The study surfaced no defect in `base.md` or
in the 14 tool descriptions attributable to this model; they already satisfy the
platform's own guidance. *Rejected: manufacturing one to justify the work* — which is
exactly what the optimizer's Hard rule 7 forbids.

**8. No `change_log.md` row.** That log records changes **to the agent** measured by a
diagnostic, one row per keep/revert. This is infrastructure and no diagnostic measured it.

## What it does not do

- **It does not make past diagnostics comparable.** None of them record an engine, and
  the raw they came from is long gone. This holds from the next run onward.
- **It does not eliminate the swap, only the silence.** With fallbacks on, a substitution
  remains possible by design; the stamp is what turns it into a line in the header.
- **It does not verify DeepInfra's 16,384-token output cap.** All three probes returned
  429 (`engine_overloaded`). Recorded as an open hazard in `docs/deepseek-v4-pro.md`.
- **It does not explore `reasoning_effort`.** FitMeal never calls `with_thinking`, so no
  effort is sent and each backend's default applies. A real, untouched lever.
- **It does not run AMG beyond one scenario.** `read_today` only, to validate the
  pipeline. No diagnostic was produced and no verdict was judged.
- **It moves the provenance digest.** `app/models/llm/**` changed, so the next diagnostic
  is not comparable with earlier ones unless it says so.

## Verification

**On the wire** — one real call through the edited `LLM::Turn`:

```
PROVIDER_ORDER  = ["streamlake", "parasail"]
messages seen   = 3
  [1] raw=Faraday::Response has_metadata=true selected=StreamLake available=17
  [2] raw=NilClass                                     (the tool-result message)
  [3] raw=Faraday::Response has_metadata=true selected=StreamLake available=17
```

**Through the harness** — `bin/rails amg:run SCENARIOS=read_today`:

```
Context: 19633d9 DIRTY (1 uncommitted) · prompt 2e351412e425 · tools 16af7d5bf8b4
         · served by StreamLake

fragment keys      → …, tokens, duration_seconds, error     (no served_by)
aggregate run      → served_by: StreamLake · provider_order: streamlake, parasail
aggregate result   → served_by: StreamLake
```

**CI**

```
PARALLEL_WORKERS=1 ruby bin/rails test   393 runs, 1208 assertions, 0 failures
ruby bin/rubocop                         183 files inspected, no offenses detected
ruby bin/brakeman -q                     0 security warnings
```

Two test doubles needed the two new chain links (`with_params`, `with_headers`) — without
them the fluent chain escaped to the real object. Diagnosed as a legitimate behaviour
change, not a test defect, and **a new test was added** asserting the provider order and
the metadata header: leaving them unasserted would have left the harness's new
comparability guarantee unprotected. Worth noting for whoever reads
`chat_stream_job_test.rb`: two of its three tests passed throughout the breakage, because
the Job rescues every error — only the one asserting `Current.user` *during* the turn
caught it.

`bin/rails test` cannot run in parallel on this Windows machine — Rails' parallelizer uses
`fork()`. Pre-existing, unrelated to this change; `PARALLEL_WORKERS=1` is the workaround.

## Follow-up, 2026-08-07 — one coupling closed, two pointers declined

A discoverability audit of the above found three candidate gaps. Only one was real.

**Added: a note in `app/models/llm/model_config.rb`.** That file invites you to rotate the
model ("Rotate by editing here"), and doing so **silently disables `PROVIDER_ORDER`** —
those slugs name backends of *this* id, so a different `DEFAULT_ID` (or `amg:run MODEL=…`)
makes the order inert and the engine a draw again. Nothing connected the two files, and
the mechanism being disabled exists precisely to prevent silent behaviour. The harm is
bounded — OpenRouter falls through to whoever serves the new model, and the `served by`
stamp still reports it truthfully — but "you believe it is pinned and it is not" is
exactly the state this work set out to abolish. Four lines of comment close it.

Only `model_config.rb` needed it: `turn.rb`'s own comment already opens by saying the
order names backends of `deepseek/deepseek-v4-pro`, so the reverse direction was covered.

**Declined: a pointer to `docs/deepseek-v4-pro.md` from `docs/architecture.md`.** That
document does not mention the LLM agent anywhere — zero matches for `llm`, `agent`, `chat`
or `OpenRouter`. A section about the model in a doc that never discusses the model would be
forced. The new document is discoverable from the `amg` skill's map and from `docs/`
itself; that is enough.

**Declined: "correcting" this record's `Branch:` line.** It reads "nothing committed — the
developer decides", which stopped being true when the work was committed and merged. But
all six records in this directory carry that same line verbatim: it is a house convention
recording the state at the moment of writing, not a live claim. Editing one of the six
would break the consistency and gain nothing.

CI after the addition: 393 runs, 1208 assertions, 0 failures; rubocop clean.
