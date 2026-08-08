# Improvement — trace-completeness closures (gaps 1, 2, 3, 8)

**Date:** 2026-08-05, 15:21 CEST
**Scope:** `test/amg/lib/runner.rb`, `lib/tasks/amg.rake`,
`.claude/agents/amg-juez.md`, `.claude/agents/amg-optimizador.md`,
`.claude/skills/amg/SKILL.md`, `test/amg/calibration/README.md`,
`possible-future-improves/trace-completeness.md`
**Status:** implemented, CI green (392 tests / 1206 assertions, rubocop 183 files
clean, brakeman 0 warnings) **and exercised against the real agent** (one paid
multi-turn run + one free forced-error run — see Verification)
**Branch:** `amg-answer-key` (nothing committed — the developer decides)

## Where this comes from

The developer asked for a reward-to-effort pass over the
`possible-future-improves/trace-completeness.md` backlog: implement the gaps with
the best ratio, leave the expensive fine-tuning ones (tokens, timing) as pending.
The analysis ranked the eight gaps; the developer approved the resulting package
via explicit questions: **the three runner fixes** (gaps 1, 2, 3), **the thinking
sidecar for the optimizer only** (gap 8), and **empirical verification with one
real scenario plus a free forced error**.

One empirical finding changed the gap-8 decision: the dev database showed the
default model (`deepseek/deepseek-v4-pro`) **does** return reasoning and ruby_llm
persists it (`thinking_text`, 171–1182 chars on every assistant message present).
So the gap was real, cheap once gap 2's per-turn mark existed, and worth taking.

## What was implemented

**1 · The rescue ships every turn that worked** (gap 1, flagged IMPORTANT). The
error merge now includes `tool_calls`, `responses`, `thinking` and
`system_prompt_digests`, all wrapped in `Array()` because a failure inside the
seed would reach the rescue before those locals are assigned. A 429 on turn 2 of
an expensive multi-turn scenario no longer discards the already-paid-for turn 1.
The judge's §2 was updated to match reality: an error fragment's
`tool_calls`/`responses` "hold only what completed before the failure, possibly
nothing" (the old "may lack … entirely" described the pre-fix shape).

**2 · Per-turn mark kills the re-attribution artifact** (gap 2, flagged
IMPORTANT). `last_answer` took the last non-empty assistant message of the whole
chat, so a turn that ended with no text silently re-attributed the *previous*
turn's reply — the judge graded a reply that never happened. Now the runner
records `mark = chat.messages.maximum(:id)` before each turn and reads only
messages past it. Two consequences, both deliberate:

- **Preambles are captured.** The turn's reply is every non-empty assistant text
  of that turn joined with a blank line — which is literally what a real user
  saw streamed (production streams every chunk). Not theoretical: the dev DB
  shows short preamble-like texts (84–144 chars) from the current model.
- **An empty turn records `null`,** which is the truth and is gradeable — the
  agent not answering IS agent behaviour. One clarifying paragraph in the
  judge's §2: a `null` entry under `status: "ok"` is judged against the
  reference like any other reply, never treated as a harness error.

**3 · Truncation raised to 1500** (gap 3). `truncate(300)` → `truncate(1500)`,
the limit the backlog doc itself measured as keeping every current tool response
intact. When a verdict turns on whether the model transcribed a tool output
faithfully, the judge can now check. Side note: OTel truncates tool results at
500, so the raw is now the most complete record that exists. The calibration
README's "(300-char truncated)" parenthetical became "truncated at the limit in
force when the case was frozen" — the frozen cases are untouched (same shape;
a content length is not shape).

**4 · Reasoning captured, judge-blind** (gap 8). The runner captures each turn's
`thinking_text` (joined across the tool loop). The rake **splits it out of the
fragment** into a sidecar — `results/raw/<ts>/<id>.thinking.json`, written only
when at least one turn produced thinking — after the aggregate (which keeps it)
has been serialized. Consumers:

- **The judge never receives it** — no path in its invocation, and its §4
  whitelist ("those paths and no others") already excludes it by construction.
  No judge-contract change needed for this.
- **The optimizer gets it** for failing scenarios: a new line in the SKILL's
  optimizer invocation ("Thinking sidecars (only those that exist)"), a map
  entry, the role-table cell, and one sentence in `amg-optimizador.md`: use it
  as evidence of *why* the agent chose as it did, but fix the visible
  behaviour, not the reasoning.

## Decisions taken, and what was rejected

**1. This package over full Option A** (the DB-dump rewrite). Option A's
*additional* gains are exactly what the developer ruled out as fine-tuning
(per-call tokens, loop structure, exact pairing of a heuristic that is currently
correct — verified in the gem: callbacks interleave per call, no concurrency
configured). And it carries a hidden cost nobody had priced: changing the
fragment shape drags the judge contract along **and forces regenerating the 8
frozen calibration cases** that are ready and still unused. Bad ratio; A stays
"the right shape if the harness is ever invested in again", per the doc.

**2. Thinking in a sidecar, not in the fragment** (developer's call among
three). The judge grades what the user saw, and the user never saw the
reasoning; putting it in the fragment invites excusing failures ("it reasoned it
out"). *Rejected: in-fragment (simpler, one artifact, but sighted judging);
rejected: not capturing (loses the only place that says why a wrong tool was
chosen).* The aggregate keeps thinking in full, so the developer can always read
it.

**3. Preambles joined into the reply, not last-text-only.** The alternative — fix
only the re-attribution and keep "last non-empty" — preserved byte-comparability
with old runs but records something no user ever saw in isolation. Faithfulness
to the streamed experience won; impact on comparability is ~nil because the
current agent rarely preambles in final replies.

**4. Sidecar existence is conditional** (only when thinking is present), so a
model that returns no reasoning produces runs identical to today's — and
calibration copies (which have no sidecars) stay indistinguishable from a
thinking-less run. Note the judge cannot infer "calibration" from a missing
sidecar: it never receives sidecar paths for real runs either.

**5. Pending, on purpose, with their triggers** — recorded so they are not
re-litigated: gap 4 (per-step timing) and gap 6 (actual model) live in
Langfuse/OTel already; gap 5 (loop structure) and gap 7 (pairing) only matter if
tool concurrency is ever configured or a tool stops returning results, and both
require the fragment-shape change rejected in decision 1.

## What it does not do

- **It does not change the fragment shape.** Same keys plus better content;
  the frozen calibration cases remain valid as-is.
- **It does not touch the token accounting** (`openai/gpt-5.6-luna` zeros) —
  provider-side, per the backlog doc.
- **It does not judge anything.** The verification run produced no diagnostic
  and updated no calibration counter: it exercised harness code, not the agent's
  quality. The judge's first calibration remains the next session's first move.
- **`reference_data_test.rb` untouched** — no executable test modified; the only
  Ruby changes are the runner's capture block and the rake's fragment writer,
  neither under test.

## Verification

```
PARALLEL_WORKERS=1 ruby bin/rails test   392 runs, 1206 assertions, 0 failures
ruby bin/rubocop                         183 files inspected, no offenses detected
ruby bin/brakeman -q                     0 security warnings
```

Plus the authorized empirical pass:

- **Real multi-turn run** (`amg:run SCENARIOS=ambiguous_then_log`, 4183 in /
  571 out tokens): the fragment carries two per-turn responses (turn 1 asks,
  turn 2 confirms — no duplication), no `thinking` key; the sidecar
  `ambiguous_then_log.thinking.json` holds per-turn reasoning (the model's
  actual "why" for each tool choice); the aggregate keeps both.
- **Forced error, zero cost** (`amg:run SCENARIOS=read_today
  MODEL=nonexistent/model-xyz`): the error fragment now ships `tool_calls: []`,
  `responses: []`, `system_prompt_digests: []` alongside `error`/`backtrace`,
  and no sidecar — exactly the contract the judge's §2 describes.
