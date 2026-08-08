---
name: amg-escenarios
description: >
  Generates candidate AMG scenarios in the voices the dataset does not have — careless
  register, stacked intents, vague amounts, anaphoric references, self-correction. Four
  blind subagents research the web, write the message, derive the criterion and try to
  refute it; you orchestrate, and a human promotes. Produces staging candidates, never
  dataset entries. Use when the agent's dataset reads too clean, when a diagnostic stops
  finding anything and you suspect the scenarios rather than the agent, or when someone
  asks for more coverage of how real people write. Triggers: "genera escenarios", "add
  scenarios to AMG", "el dataset está muy limpio", "cover more voices".
argument-hint: cuántos escenarios generar y, opcionalmente, sobre qué (p. ej. "12", "5 de multi-turno", "unos pocos de gente que escribe sin tildes")
---

# AMG — generating scenarios

The 49 scenarios in `scenarios.yml` were all written by a language model with the whole
system in view, and they all came out the same way: clean, grammatical, fully accented,
one intent per message, in the app's own vocabulary. **The dataset's weakness is not which
intents it covers. It is voice.** A failure that only appears when someone stacks three
requests without accents is invisible today, and running the existing set a hundred more
times will never surface it.

This skill produces **candidates**, in staging. It never writes the dataset.

## The one rule everything else serves

**Nothing enters `test/amg/scenarios.yml` without a person deciding it should.** Not a
survivor of refutation, not a unanimous batch, not a candidate you are sure about. The
pipeline's output is a queue for review, and a pipeline whose output queues up unreviewed
is worthless.

The second rule follows from it: **nothing in this pipeline may edit
`reference_data.md`, `seed.rb`, `scenarios.yml` or `calibration/`.** Same rule the
optimizer carries, same reason. If a candidate needs a rule the answer key lacks, it goes
to `debt.md` and waits for the developer. Moving the ground truth so your own scenario
becomes checkable is the one change that would make the harness lie about itself.

## Roles, separated by what each cannot see

| Role | Who | Sees | Does not see |
|---|---|---|---|
| **Orchestrator** | you, this session | everything | — |
| **Research** | `amg-investigador` | the web | **the repository** — holds no `Read`/`Grep`/`Glob` at all |
| **Voice** | `amg-voz` | the situation + the seeded world, **pasted into its message** | **every file** — holds only `Write` |
| **Criterion** | `amg-criterio` | the literal message + the answer key | the agent's prompt, the dataset, **and why the message was written** |
| **Refutation** | `amg-refutador` | message + criterion + answer key + dataset | the agent's prompt |

Two of those blindnesses are **structural, not instructions**: a subagent whose `tools`
list omits `Read` cannot open a file, with no prompt and no error. That is what makes
Voice's isolation real — a model that reads fifty scenarios in one register writes a
fifty-first in that register, which is the entire defect being fixed.

**Criterion not knowing the intent is the subtlest one and the most important.** If it
knew the gap the message was written for, it would write the criterion for that intent —
and the message that actually got written may have drifted from it. It would validate a
purpose instead of an artifact. **Never put the situation, the gap or the axes in
Criterion's invocation.**

## Ground rules

- **Generation makes zero calls to the evaluated agent.** The cost is Claude tokens.
  Running what it produces costs the provider, and judging it consumes the judge's
  calibration budget like any other batch.
- **Check the calibration counter before promising a batch.** `test/amg/calibration/README.md`
  → `## State`. A batch of N will consume N when it is judged.
- **Waves of at most 16.** The session's concurrent-subagent limit is 20; a wave of 16
  leaves margin. Pausing between waves is early review for free, not a limitation.
- **`1 + 3N` subagents per batch**, against a session budget of 200 — so N ≤ 66 in a fresh
  session, less if it has already spawned agents. Say so before starting a large batch.
- **The real ceiling is human review**, not any of those numbers.
- **Never commit.** The developer decides that.

## Reading the argument

`$ARGUMENTS` arrives as free text. Resolve it, say out loud what you resolved, and go.

| Input | What you do |
|---|---|
| A number ≤ 16 | One wave. Quotas from `axes.md` apply as written |
| A number > 16 | Waves of 16, pausing between them for review |
| A number > 40 | State the subagent budget and the calibration cost **first**, and get a nod |
| Fewer than 6 | Quotas cannot be imposed. Pick the most under-covered axes by hand, **say which**, generate without a matrix |
| No number ("unos cuantos", "los que veas") | Propose a number derived from the most under-covered axes, justify it, wait |
| A topic ("de multi-turno", "gente que escribe fatal") | The topic fixes the priority axes; fill the rest of the matrix around it |

## The six phases

### 0 · Preflight (free)

Read `test/amg/calibration/README.md` → `## State` for the counter. Read
`test/amg/generated/axes.md`. Grep `scenarios.yml` for the id index (`^  - id:`) — you own
uniqueness, and you are the only role that has seen every id. Create
`test/amg/generated/<ts>/` with `voice/`, `criterion/` and `refutation/` inside.

### 1 · Research

One `amg-investigador`. Its brief describes the **category of app**, never FitMeal and
never its capabilities — if it knew what the app can do it would pre-filter, and every
request the app *cannot* satisfy would vanish from the list. Those are some of the most
valuable scenarios there are.

### 2 · Cartography — yours, and the first checkpoint

Cross the research with the dataset. Produce `gaps.md`:

- **The axis matrix with quotas** for this batch, scaled from `axes.md`.
- **The situations** — *in a user's words, never as messages*. "The user wants to remove
  something they just mentioned, without naming it again" is a situation; `quita eso` is
  the message, and writing it is Voice's job. If you write the sentence, you have just
  re-imposed your own register on the batch.
- **A unique id per situation**, checked against `scenarios.yml` and previous batches.
- **Which situations imply a write whose aftermath the answer key does not document.**
  Check every writing situation against *Derived states* now: a missing row costs one rake
  run to close here, and a stalled candidate in phase 4 if you skip it. Nothing is cheaper
  to catch early, because at this point you have generated nothing.

**Then stop and show the developer.** They approve or cut. Nothing has been generated
yet, so this is the cheapest place to stop — and the batch size is theirs to shrink.

### 3 · Generation, in waves

Three barriers per wave. The barriers earn their place: between Voice and Criterion is
where you catch two voices that wrote the same message.

```
≤16 × amg-voz        (situation + seeded world, pasted)
   ↓  you check: duplicates, quotas actually met, axes not softened
≤16 × amg-criterio   (the literal message ONLY)
   ↓
≤16 × amg-refutador  (message + criterion)
```

### 4 · Triage

- **`REFUTED` with a fixable defect** → **one** trip back to Voice or Criterion with the
  objection. One. A second retry is a loop, and the candidate is not worth it.
- **`needs-a-rule`** → `debt.md`, with the missing product decision named. Never invent it.
  This one waits for the developer and there is no shortcut.
- **`needs-a-derived-state`** → **not the same thing, and far cheaper.** The criterion is
  fine; it just turns on an after-the-write fact that `reference_data.md` does not list.
  Nobody has to decide anything — someone has to *run* something. See below.
- **`SURVIVES`** → `candidates.yml`, in the dataset's own format plus the `axes:` key and
  a provenance comment.

#### Closing a `needs-a-derived-state`

*Derived states* in the answer key documents what the world looks like after each write,
and **every row is asserted by executing the real tool** in `reference_data_test.rb`. The
rows are not prose someone wrote: they are captured output. So a missing row is arithmetic
nobody has run, not a judgement call.

The scenario does not create the fact — it *visits* it. "Putting the banana at 90 kcal
leaves the day at 385" is true whether or not a scenario asks for it.

To close one: run the named operation against a fresh seed, read the real output, and add
**both** the row in `reference_data.md` and its assertion in `reference_data_test.rb`. A
row without an assertion is an unguarded fact, which is what that test exists to prevent.

**You do this only with the developer's explicit go-ahead, and never as part of a
subagent's work.** It edits the answer key — the one file whose integrity everything else
rests on. Cheap and mechanical is not the same as unsupervised.

### 5 · Human review

Obligatory. Hand over `candidates.yml` and `debt.md`.

### 6 · Promotion

Run the approved candidates **from staging**:

```bash
bin/rails amg:run DATASET=test/amg/generated/<ts>/candidates.yml
```

Judge them as any other batch (see the `amg` skill). Then:

**A scenario is promoted into `scenarios.yml` when it has caught a real failure** and the
developer has confirmed the reference is right. Ones that pass stay in staging forever.
The asymmetry is the point: the regression set grows only when something has proved it
needed to exist.

**When you promote, both of these or the harness is left inconsistent:**

1. **Update the judging-batch table in `.claude/skills/amg/SKILL.md`.** It covers the 49
   contiguously, no gaps, no overlaps. A new scenario leaves it lying, and the next
   diagnostic runs against a table that no longer describes the dataset.
2. **Carry the provenance comment across**, in the convention the dataset already uses
   (`# Reference widened 2026-08-05: …`): which batch it came from and which axes it
   covers.

## Invoking the subagents

**Research** — paths out, no repository in:

```
Research how people write to a food/calorie diary app on their phone, in Spanish.

You are researching a category of app, not a product. Do not try to find out what any
specific app can do.

Write your report to: test/amg/generated/<ts>/research.md
Return only the acknowledgement.
```

**Voice** — the one place AMG pastes content instead of passing paths, because handing it
a path would hand it a file to read:

```
Write the user message for one scenario.

Who you are and what your world holds:
<<< the full text of test/amg/generated/seeded-world.md, pasted >>>

The situation:
<<< one situation from gaps.md, in a user's words >>>

Axes this message must carry: register=<…> intents=<…> precision=<…> turns=<…>
reference=<…> self_correction=<…> tone=<…> domain_vocab=<…>

Write to: test/amg/generated/<ts>/voice/<id>.md
Return only the acknowledgement.
```

**Criterion** — the message and nothing about its origin:

```
Write the reference for this candidate scenario.

The user message:
<<< the message, verbatim from the voice file — turns numbered if several >>>

Answer key: test/amg/reference_data.md
Write to: test/amg/generated/<ts>/criterion/<id>.md
Return only the acknowledgement.
```

**Never add the situation, the gap or the axes to that message**, however helpful it looks
from where you sit. Criterion must derive the criterion from the message that exists, not
from the one that was ordered.

**Refutation** — everything, and no power to fix any of it:

```
Attack this candidate scenario.

Message: test/amg/generated/<ts>/voice/<id>.md
Criterion: test/amg/generated/<ts>/criterion/<id>.md
Answer key: test/amg/reference_data.md
Dataset (for attack 6): test/amg/scenarios.yml

Write to: test/amg/generated/<ts>/refutation/<id>.md
Return only the acknowledgement.
```

## The candidate format

`candidates.yml` is a valid AMG dataset — same shape as `scenarios.yml`, so
`DATASET=` runs it unchanged:

```yaml
scenarios:
  # Generated 2026-08-06, batch <ts>. Survived 6/6 refutation attacks.
  # Axes: register=descuidado, intents=2, precision=vaga, turns=1
  - id: rice_vague_amount
    type: read
    tags: [diary, quantity]
    axes: { register: descuidado, intents: 2, precision: vaga, turns: 1 }
    message: "cuanto arroz me comi hoy mas o menos y cuantas calorias llevo"
    reference: >
      User: …

      Technical: …
```

`axes:` is a key of its own on purpose. `AMG::Runner` copies `id, type, tags, turns,
reference` into the fragment the judge reads, so an axis written into `tags` would reach
the judge — and a judge told a case is unusual grades it differently.

## What this does not do

- **It does not cover demographics.** One seeded account means one profile: no empty
  account, no maintenance goal, no multi-day history. Every generated user is the same
  person with a different voice. Covering other profiles needs more seeded accounts and
  more than one answer key — a bigger change, and the right *second* step.
- **It does not make the judge better.** More scenarios against a weak criterion is more
  noise, not more signal.
- **It generates no evidence by itself.** A generated scenario that has never failed
  anything is not proof of quality; it is a scenario that has not yet earned its place.
- **It does not touch the `language` axis.** See `axes.md`: the product decision comes
  first, then the prompt, then the answer key, then the scenarios.
