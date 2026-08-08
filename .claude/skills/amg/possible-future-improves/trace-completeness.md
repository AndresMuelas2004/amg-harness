# Idea — completing the raw trace

**Status:** partially implemented. Written 2026-08-04 from a design discussion;
gaps 1, 2, 3 and 8 were closed on 2026-08-05 (see
`../improves-implemented/2026-08-05_1521-trace-completeness-closures.md`), and
**gap 6 on 2026-08-06** (see
`../improves-implemented/2026-08-06_1220-provider-routing-and-served-by-stamp.md`)
— against this document's own verdict, which had parked it with OTel. Gaps 4, 5
and 7 stay open by choice. Everything below was verified against `db/schema.rb`,
the installed gems and a real raw file — not recalled.

**Flagged IMPORTANT (2026-08-05 audit):** gap 1 (the rescue branch) and gap 2
(the `last_answer` query) were re-confirmed by an external review of the
committed harness and upgraded from "telemetry loss" to verdict-affecting:
the rescue branch also ships the judge an error fragment **without** the
`tool_calls`/`responses` keys its contract assumes, and `last_answer` has a
second failure mode — a turn that ends with no non-empty assistant text
silently re-attributes the *previous* turn's reply (details in the table).
Both were closed on 2026-08-05: the full rescue merge and the per-turn mark.

**Closed since:** the missing *rendered system prompt* — originally gap 1 and
rated here as the worst severity-to-cost ratio of the list — **is implemented**.
`AMG::Runner` now captures the prompt before every turn (deduplicated by digest),
the 14 tool definitions and the git state, and `SKILL.md` requires the resulting
stamp in every diagnostic. The numbering below starts after it.

**Also closed (2026-08-05):** gap 1 — the rescue now merges `tool_calls`,
`responses`, `thinking` and the prompt digests, so a failed scenario ships every
turn that worked; gap 2, both modes — a per-turn id mark scopes the capture: the
turn's texts are joined (preambles included, what a user saw streamed) and an
empty turn records `null` instead of the previous turn's reply; gap 3 —
`truncate(300)` → `truncate(1500)`, the limit measured below; gap 8 — per-turn
`thinking_text`, split by the rake into a `<id>.thinking.json` sidecar that only
the optimizer receives. The table below is kept as written, for the record.

## The problem

The raw JSON is the **only** input the judge reads. Whatever the runner fails to
serialize does not exist as far as the diagnostic is concerned.

Today `runner.rb` captures the turn through two ruby_llm callbacks and one
"last answer" query:

```ruby
chat.before_tool_call { |tc| tool_calls << { turn:, tool:, params: } }  # :46
chat.after_tool_result { |result| attach_result(tool_calls, result) }  # :47
responses << last_answer(chat)                                          # :53
```

That is enough to judge *"right tool? honest answer?"* — which is what AMG was
built for — but it drops several things that matter the moment a verdict gets
contested or an optimisation needs explaining.

## What the raw actually loses

| # | Lost | Evidence |
|---|---|---|
| 1 | **CLOSED 2026-08-05 · Every trace of earlier turns when a later one raises** | `:61-63` — the rescue branch merges `status`/`error`/`backtrace` and **not** `tool_calls`/`responses`, which are populated and in scope. The error fragment also reaches the judge without those keys, which its contract assumes are always present |
| 2 | **CLOSED 2026-08-05 · Any assistant text that isn't the final block** | `last_answer` takes `.order(:id).last` (`:81`) — a preamble emitted before a tool call is discarded. Worse: a turn that produces no non-empty assistant text (empty provider reply, tool-only finish) makes `last_answer` return the **previous** turn's reply, so `responses` silently duplicates it and the judge grades a reply that never happened on that turn |
| 3 | **CLOSED 2026-08-05 · The tail of long tool results** | `result.to_s.truncate(300)` (`:77`); visible in `2026-08-03_123156.json`, where `list_day` is cut with `...` right before Arroz blanco |
| 4 | **Per-step timing** | one `duration_seconds` per scenario (`:58`); model latency and DB time are indistinguishable |
| 5 | **Structure** | `tool_calls` is a flat list with a `turn` field; the number of tool-loop iterations is not recoverable |
| 6 | **CLOSED 2026-08-06 · The model that actually answered** | only the requested id is stored (`:23`); OpenRouter routes. Measured: with `tools` one backend served 27/27, but 16 identical tool-less calls **switched mid-burst**, and two pinned backends answered the same prompt in a table and in prose, 3/3 each — so the engine was an unrecorded variable, not a curiosity |
| 7 | **Correct call↔result pairing under stress** | `attach_result` pairs "the latest call with no result yet" (`:76`) — a heuristic that silently misattributes if a call ever produces no result, or if two tools run at once |
| 8 | **CLOSED 2026-08-05 · Reasoning content** | never captured; the agent's `thinking_*` output is invisible in the raw |

Number 1 is the only one that is a plain defect. The rest are deliberate
simplifications that happen to have aged.

## The discovery: most of it is already in Postgres

`acts_as_chat` persists far more than the runner reads.

```
messages: role · content · content_raw(json) · created_at
          input_tokens · output_tokens · cached_tokens · cache_creation_tokens
          thinking_text · thinking_tokens · thinking_signature
          model_id → models          tool_call_id → tool_calls

tool_calls: name · arguments(jsonb) · tool_call_id(unique) · message_id
```

Two consequences worth stating plainly:

- Every tool call is stored **with its exact arguments and linked to its result
  by a foreign key**. The `attach_result` heuristic is reconstructing, badly,
  a relation the database already holds exactly.
- Tokens are stored **per message**, including prompt-cache tokens. The runner
  aggregates them per scenario and throws the breakdown away.

The system prompt is in there too — `with_instructions` persists it as a
`role: "system"` message (ruby_llm 1.16, `active_record/chat_methods.rb:299`).
The runner no longer depends on that: it renders the prompt itself through
`LLM::Instructions` before each turn, which costs one call and sidesteps the
replacement trap described below.

## Why each gap matters when judging

- **(1) Turns lost on error.** `edit_item_complete_bread` and the other
  multi-turn scenarios are the expensive ones. A 429 on turn 2 currently
  discards a perfectly good, already-paid-for turn 1.
- **(2) Preamble text.** What the harness records is not always what a real user
  would have seen streamed. Low impact with the current agent, real if the model
  ever starts narrating before acting. The re-attribution mode is worse than the
  loss mode: a duplicated reply in a multi-turn scenario is judged as if the
  agent had said it twice, and nothing in the raw marks it as an artifact.
- **(3) Truncation.** When a verdict turns on whether the model transcribed the
  tool output faithfully, the judge sometimes cannot check.
- **(8) Reasoning.** When an agent picks the wrong tool, `thinking_text` is
  frequently the only place that says why.

## Classification

| | What | Effort |
|---|---|---|
| **A · Data exists, just serialize it** | all assistant messages, reasoning, untruncated tool results, exact pairing, per-call tokens, per-message model, loop structure | Conceptually simple (change the source: callbacks → `chat.messages`), but a rewrite of the capture block, with one trap (below) |
| **B · Data doesn't exist, trivial to produce** | per-tool stopwatch, adding `tool_calls`/`responses` to the rescue branch | Minutes |
| **C · Not obtainable reliably from the runner** | real per-request latency, internal retries, ~~effective provider behind OpenRouter~~ (moved to B and done, 2026-08-06), `finish_reason` | Don't — it duplicates OTel, which already runs |

## Option A — dump the persisted conversation (recommended)

Stop reconstructing the turn from callbacks; read it back from the database
after each turn.

```ruby
mark = chat.messages.maximum(:id).to_i
chat.create_user_message(text)
LLM::Turn.call(chat, model: @model)
turn_messages = chat.messages.where("id > ?", mark)
                   .includes(:tool_calls).order(:id)
```

That single query resolves gaps 2, 3, 5, 7 and 8 at once, and gives per-call
tokens for free. Keep `before_tool_call`/`after_tool_result` only for what the
database cannot provide: a stopwatch per tool.

**The trap: the next scenario destroys the evidence.** `AMG::Seed.run` starts
with `user.chats.destroy_all`. The dump has to happen inside the scenario. This
also means the rescue branch should read from the DB *before* returning, so a
failed scenario still ships the turns that worked.

*(A second trap applied to the system prompt — `with_instructions` runs with
`append: false` every turn, so a profile-writing scenario overwrites turn 1's
prompt with turn 2's. That is why the implemented capture renders the prompt
per turn instead of reading the last persisted system message.)*

## Option B — patch the callbacks in place

Minimum intervention, no change of source:

1. Add `tool_calls: tool_calls, responses: responses` to the rescue merge
   (`:61-63`). **Two words, fixes the only real defect.**
2. Raise or drop `truncate(300)`.

Cheap, uncontroversial, and worth doing regardless of whether A ever happens.
It does not fix pairing (7), structure (5), reasoning (8) or per-call tokens.

## Option C — leave the rest to the OTel trace

The instrumentation already shipping to Langfuse
(`config/initializers/opentelemetry.rb`) emits, per model call and per tool
call (verified in `opentelemetry-instrumentation-ruby_llm-0.7.0`,
`patches/chat.rb`):

```
gen_ai.system_instructions · gen_ai.input.messages · gen_ai.output.messages
gen_ai.usage.{input,output,cache_read,cache_creation}_tokens
gen_ai.response.model · gen_ai.request.temperature · gen_ai.conversation.id
gen_ai.tool.{name,call.id,call.arguments,call.result,description}
```

with real timestamps and proper span nesting. `capture_content` is on outside
production (`:31`), so AMG runs — which execute in development — are already
being traced in full.

Everything in class C above is already solved there. Rebuilding it in Ruby
would mean wrapping the HTTP client to re-derive what a span already knows.

## Comparison

| | A — dump the conversation | B — patch the callbacks | C — use the OTel trace |
|---|---|---|---|
| Fixes gaps | 2,3,5,7,8 (+1 if the rescue reads the DB) | 1,3 | 4,6 |
| Code changes | rewrite the capture block in `run_scenario` | ~2 lines | none |
| Pairing | exact (foreign key) | still heuristic | exact |
| Raw file size | grows a lot — see below | grows a little | unchanged |
| Dependency | none (own DB) | none | Langfuse keys configured |

## The size problem (nobody wants a 250 KB raw)

Measured, not estimated:

| | Size |
|---|---|
| `base.md` | 2 872 B |
| Rendered system prompt (base + context) | 3 010 B |
| Full 49-scenario raw before provenance | 93 721 B (91 KB) |
| Per scenario, before provenance | ≈ 1.9 KB |
| Provenance block as implemented (prompt + 14 tool schemas + git) | 14 214 B |

Storing the prompt once per scenario would have added 49 × 3 KB ≈ 152 KB and
**nearly tripled the file** with near-identical copies. Deduplicating by digest
and keeping only a per-turn digest in each scenario brings that to a single copy
— two when a scenario writes the profile (`update_weight`, `update_goal`,
`update_profile_guard`), which genuinely runs turn 2 under a different prompt.
Measured cost: **+15 %**, not +167 %. Bytes here are context budget for the
judge, not just disk.

Same logic applies to untruncated tool results: 95 tool calls in the measured
run, so raising the limit is cheap, but dumping every `list_day` payload in full
across a 49-scenario run is not free either. A limit of ~1 500 chars keeps every
current tool response intact without opening the floodgates.

## What this does NOT solve

- **Cost is unchanged.** Same scenarios, same tokens spent on the agent. This
  only changes what gets written down afterwards.
- **It does not make the judge better by itself.** More context can just as
  easily mean more noise; a system prompt repeated 49 times is worse than
  useless. The value is in *targeted* completeness, not in dumping everything.
- **It does not fix the broken token accounting** seen with
  `openai/gpt-5.6-luna` (2 853 input tokens across 49 scenarios, i.e. missing).
  That is the provider/ruby_llm persisting nothing; per-message reads would
  faithfully report the same zeros.
- **It does not replace Langfuse** for latency, retries or routing.

## Open questions

1. Are the diagnostics actually being blocked by any of the remaining gaps
   today, or is this a fix in search of a symptom? Seven diagnostics were
   written without them. (The prompt gap was the exception that justified
   acting: it is invisible by nature — you cannot miss the prompt you never
   had — and all seven diagnostics predate the last edit of `base.md`, so none
   of them can be tied to a known prompt version.)
2. If the raw grew to include reasoning and full messages, would the judge read
   *better* or just *more*? Worth trying on one scenario before committing.
3. Should the runner keep any callbacks at all, or is a per-tool stopwatch not
   worth the double bookkeeping?
4. Does anything else depend on the current raw shape? (Nothing in the repo
   does; the diagnostics quote it by hand.)

## Verdict

**Do Option B now, specifically the rescue-branch fix** — it is two words and it
is the only genuine defect left on the list; everything else is a trade-off
someone chose on purpose.

**Option A is the right shape** if the harness is ever invested in again: it
replaces a heuristic with a foreign key and makes the raw self-explanatory.

**Option C needs no work** — it already runs. Just remember it exists the day a
verdict depends on latency or on which provider actually served the call.
*(That day came on 2026-08-06, and Option C was the wrong answer for it — see the
2026-08-06 note below.)*

**2026-08-05 — done.** Option B was applied in full, plus the cheap half of A
without changing the fragment shape: the per-turn mark (closing both modes of
gap 2) and the thinking sidecar (gap 8, empirically confirmed: the default model
does return `thinking_text` and ruby_llm persists it). What remains open — 4, 5,
7 and the full rewrite — stays deliberately unscheduled; the calibration set
freezing the current fragment shape is the standing reason not to restructure.

**2026-08-06 — gap 6 closed, and this document's verdict on it reversed.** Two
things the classification above got wrong, both worth stating because the same
reasoning could mis-park a future gap. First, "not obtainable reliably from the
runner" was an assessment made without knowing OpenRouter exposes the routing
decision directly: the request header `X-OpenRouter-Metadata: enabled` returns an
`openrouter_metadata` block naming the selected backend, so the cost was four
lines and a header, not the HTTP-client wrapping this document feared. Second and
more fundamental: **deferring to OTel put the answer out of band.** The raw is
gitignored and the diagnostic is the committed artifact, so a Langfuse span does
not help whoever reads a diagnostic six months later — which is precisely the
argument that put the provenance stamp in the diagnostic rather than only in the
raw (2026-08-04, decision 1). Class C should be read as "don't rebuild latency and
retries", not "don't record anything a span also records". The fragment shape did
change for the judge — `served_by` is stripped from it exactly like `model` and
`thinking` — so the calibration set is untouched.
