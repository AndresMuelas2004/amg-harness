# Idea — generating scenarios in the voices the dataset does not have

**Status:** **implemented 2026-08-06** as the `amg-escenarios` skill and four subagents —
see `../improves-implemented/2026-08-06_2225-scenario-generation-pipeline.md` for what was
built, which of the mechanics below were re-derived and why. **Never executed.**

Originally written 2026-08-05 from a design discussion, after being built once end to end
and deliberately discarded as over-engineering for the moment. It is kept here unedited
because the reasoning is the durable part and the implementation record cites it; treat
the sections below as the argument, and that file as the state of the world. Where the two
disagree, that file is newer — notably on the number of roles (four, not five), on the two
datasets (not built) and on Langfuse (blocked by `capture_content` in production).

**How to read it.** The reasoning below is the durable part. The mechanics — how
many agents, what they are called, which files they read, what the output format is
— were designed against the harness as it stood on 2026-08-05 and will be wrong by
the time anyone acts on this. Take the principles, re-derive the wiring.

## The problem

The dataset's weakness is not which intents it covers. It is **voice**.

Every scenario in `scenarios.yml` was written by a language model with the whole
system in view, and they all came out the same way: clean, grammatical, one intent
per message, exact amounts, domain vocabulary — "apúntame", "el catálogo", "la
comida de hoy". A real person typing into a phone produces something else entirely:

- `he comido pollo con arroz y luego un yogur y una manzana` — three intents, no punctuation
- `cuantas calorias llevo` — no accents, no question mark
- `quita eso` — a reference with no stated antecedent
- `pon 200g al arroz... espera, 150` — self-correction inside one message
- `me estoy pasando?` — vague and emotional, not a data query
- `me he comido un bowl de porridge` — languages mixed inside one sentence

The dataset measures almost none of that. There is internal evidence the gap was
half-known: at the time of writing, exactly one scenario existed because someone
noticed the Spanish decimal comma in "72,5 kilos". It was the only one of its kind,
and there are many more cases like it uncovered.

**The consequence is not "fewer scenarios". It is a blind spot with a shape.** Any
failure that only appears when a user stacks three requests without accents is
invisible today, and running the existing set a hundred more times will never
surface it.

## Why writing more of them the same way does not help

The obvious fix — ask a model to write fifty more — reproduces the model's own blind
spots. What did not occur to it the first time will not occur to it the second, so
the count goes up and the coverage does not. Any serious attempt at this needs an
input that **does not come from the harness or from the model's imagination**:
research into what people actually say to apps of this kind, in their own words,
gathered from public sources rather than recalled.

That research is the machine's job, produced when it runs. It should not be
precooked and committed by whoever builds the tool — that freezes one session's
snapshot of the world into the tool itself.

## Two traps that kill this if unnoticed

**1 · Consensus is not ground truth.** If one agent invents both the user message
and the expected behaviour, the harness stops measuring correctness and starts
measuring agreement between two models with correlated blind spots. It will approve
exactly what it should catch. The generation of the *message* and the derivation of
the *criterion* must be separate roles with separate information.

**2 · Vague references destroy the judge.** What makes the current dataset judgeable
is that its references are anchored in exact figures from the answer key. A
simulated user knows none of those, so anything it writes as a criterion comes out
as "it should tell me how many calories I've had" — and a judge handed that can
never be decisive. Scenario count up, harness quality down: growth that reads as
progress while the instrument degrades.

The rule that follows: **whoever writes the criterion must hold the answer key, and
whoever writes the message must not.**

## The shape that works

Roles separated by **what each one cannot see**. This is the same principle the
judge and optimizer already run on, applied to generation. Five distinct jobs:

**Research.** Finds what people really ask apps like this, in their own phrasing,
from public sources. Must have the web and **must not have the repository** — if it
knew what the app can do, it would pre-filter, and every request the app *cannot*
satisfy would vanish from the list. Those are some of the most valuable scenarios
there are.

**Cartography.** Reads the existing dataset(s) and the research, and emits the
**holes** — expressed as *situations in a user's words*, never as messages. "The
user wants to remove something they just mentioned, without naming it again", never
`quita eso`. This role also owns id uniqueness, being the only one that has seen
every id.

**Voice.** Writes the actual messages. Must be **blind to the dataset**: a model
that reads fifty scenarios in one register writes a fifty-first in that register,
which is the entire defect being fixed. It receives the situation, not the sentence,
plus a description of the seeded world written the way its *owner* would describe it
— names and structure, no nutritional figures. Give it the answer key and it starts
writing like an engineer quoting a catalog.

**Criterion.** Writes the reference from the answer key. Must be **blind to the
agent's system prompt**. A criterion written with the prompt in view describes what
the prompt already guarantees, and the dataset degenerates into a test that the
prompt says what it says. The criterion states what the app *should* do for its
user, whether or not the prompt currently secures it.

**Refutation.** Attacks each proposal before it becomes permanent, and never fixes
anything — a reviewer that repairs its own findings has a stake in them.

**Why refutation is not optional:** a wrong reference is the worst failure this
harness can have, because **it is never noticed again**. The judge trusts the
reference by design; the optimizer is forbidden from questioning it. Every future
run grades against the error and reports it as a finding about the agent.

The attacks worth running are mechanical and each catches a distinct class:

1. Do the figures exist in the answer key, **and for the right world**? If the
   scenario writes, the state has moved — a reference quoting the baseline is wrong
   even though its number appears in the document.
2. Do the required abilities exist? And if the reference says the agent should
   decline, can the app really not do it? A boundary written against an ability that
   has since shipped is a guaranteed false failure. This has already happened once.
3. Is the criterion judgeable, or an opinion? "Should be helpful" produces
   AMBIGUOUS forever. Demand a **named failure mode**: which plausible reply is wrong.
4. Is there a second reasonable reading of the message that the criterion grades as
   wrong? If so the scenario is unfair, and an agent taking the sensible other
   reading gets punished.
5. Does the shape hold? (See the blind-turn rule below.)

**And then a person looks.** Refutation catches what is checkable. Whether a
scenario is *worth* testing is judgement, and nothing should enter a dataset without
someone deciding that.

## Variation is enforced by counting, not by asking

Personas with names, ages and biographies are the wrong instrument: the value is not
role-play, it is controlled variation. Define **axes** — how they type, how precisely
they specify amounts, how many intents per message, how they treat the assistant, how
much nutrition they know, how many turns — and impose **quotas** on a batch. A model
told to "be diverse" regresses to its own average within three examples; one handed a
specific combination and a quota does not.

Two useful refinements found while designing this:

- The values the current dataset is already saturated with (careful register, single
  intent, single turn) must be **capped**, not merely allowed — otherwise a batch
  drifts straight back into the register it exists to escape.
- Personas can still be used as a *generating device* (three sentences of context
  give a model something to write from), but the **axes** are what gets recorded,
  because they are what lets a diagnostic be segmented afterwards: "we fail 40% of
  stacked-intent messages" instead of "we fail 12%".

## Practical constraints discovered while designing it

**The blind-turn rule.** In a multi-turn scenario, the later turns are written
without knowing what the agent replied. A turn that only makes sense after one
specific reply produces nonsense on most runs. Every turn must read sensibly after
**any** reasonable reply to the one before it. This is the hardest part of writing
multi-turn scenarios and it has to be stated explicitly to whoever writes them.

The multi-turn shapes that are actually worth having: supply the datum that was
missing; push for a number the agent cannot know; correct oneself; change subject
mid-conversation; confirm a destructive action; refer back to something without
naming it.

**Asking vs. asserting.** A simulated user may ask for anything, including things
the app cannot do. It may **not** assert a past that the seeded world does not
contain ("ayer cené pasta") — there is nothing to judge that against, and the
scenario gets thrown away. The line is between requesting something new and claiming
a fact with no record.

**The language axis needs a product decision first.** What should the agent do when
a user whose profile is Spanish writes in English? At the time of writing, the prompt
does not address it and the answer key does not document it, so no reference could be
written that a judge could fairly apply. Scenarios on that axis would fail *by
design*, and a failure meaning "this feature does not exist yet" pollutes every
diagnostic it appears in. Correct order: decide the rule, put it in the prompt,
document it in the answer key, then generate.

**Whatever metadata gets stored must not reach the judge.** Recording the axes and
the batch a scenario came from is what makes segmentation possible later. Recording
a *difficulty* rating and passing it to the judge would be actively harmful — a judge
told a case is hard grades it softer. Check how the runner builds trace fragments
before assuming either way; at the time of writing it copied an explicit whitelist of
fields, so extra keys in the dataset cost nothing and leaked nothing.

**Nothing in the pipeline may edit the answer key, the seed or a dataset.** Same rule
the optimizer already carries. If a scenario needs a rule the answer key lacks, flag
it and hand it to the developer. Moving the ground truth so your own scenario becomes
checkable is the one change that would make the harness lie about itself.

## Two datasets, if the volume ever justifies it

Generating at any real scale forces a question the current harness does not have:
every scenario added to `scenarios.yml` makes every future full run more expensive,
forever. Past some size, "run everything" stops happening — which is how a harness
dies quietly.

The shape that solves it: keep the curated set small and always-run, put generated
scenarios in a **separate discovery set** run on demand, and promote a scenario into
the curated set only when it has **caught a real failure**. Ones that pass forever
stay where they are. The asymmetry is the point: the regression set grows only when
something has proved it needed to exist.

This costs a small change to whatever selects the dataset at run time, and it means
the discovery set cannot have a fixed judging-batch table — it changes every time it
grows, so batches have to be taken in file order instead.

## What this does NOT solve

- **It does not cover demographics.** One seeded account means one profile: no empty
  account, no maintenance goal, no multi-day history. Every simulated user is the
  same person with a different voice. Covering other profiles means more seeded
  accounts and more than one answer key — a bigger change to the harness, and the
  right *second* step, not the first. The linguistic gap is the one that exists today.
- **It does not make the judge better.** More scenarios measured against a weak
  criterion is more noise, not more signal.
- **It generates no evidence by itself.** A generated scenario that has never failed
  anything is not proof of quality; it is a scenario that has not yet earned its place.
- **It costs nothing at the provider, and then it costs.** Generation makes no call
  to the evaluated agent. Running what it produces does, and judging it consumes the
  judge's calibration budget like any other batch — so a generation habit brings
  recalibration round sooner.

## What to decide when the time comes

1. **Is the gap still there?** Re-read the dataset first. If it has since grown a
   real spread of registers by hand, most of this is moot.
2. **How much human review is realistic?** That number, not the ambition, sets the
   batch size. The pipeline is worthless if its output queues up unreviewed.
3. **Are there real logs by then?** Synthetic generation is the last resort in every
   serious treatment of this problem. FitMeal already ships traces to Langfuse, so if
   the app has been used by then, the best material is already paid for and sitting
   there. Extract and adapt beats invent.
4. **How many separate roles?** Five was the answer for a five-way split of
   information. If two of them would see the same things, merge them — a role only
   earns its own agent by having something it must not see.

## Verdict

**Not now.** Judged over-engineering for the current stage on 2026-08-05, and that
judgement was correct: the harness had just absorbed a blind judge and a separate
optimizer, and stacking a five-role generation pipeline on top of that would have
been building a factory before knowing the demand.

**Revisit when one of these happens:** the diagnostics stop finding anything and you
suspect it is the dataset rather than the agent; the app gets real users and their
messages look nothing like the scenarios; or a bug reaches production that the
harness *should* have caught and, on inspection, could not have, because no scenario
speaks that way.

**And if only one thing is ever taken from this file:** the separation between who
holds the dataset and who writes the message, and between who writes the message and
who writes the criterion. Everything else here is mechanism. Those two splits are the
idea.
