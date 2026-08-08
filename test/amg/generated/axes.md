# The axes — variation enforced by counting, not by asking

A model told to "be diverse" regresses to its own average within three examples. One
handed a specific combination and a quota does not. These are the dimensions AMG's
generated scenarios vary along, and the quotas a batch must satisfy.

**Personas are not the instrument.** Names, ages and biographies are role-play; what the
harness needs is controlled variation. A persona may still be used as a *generating
device* — three sentences of context give a writer something to work from — but the
**axes** are what gets recorded, because they are what lets a diagnostic be segmented
afterwards: *"we fail 40% of stacked-intent messages"* instead of *"we fail 12%"*.

## Where they are stored, and where they must not be

Recorded in a **key of their own** in the scenario YAML:

```yaml
  - id: rice_vague_amount
    type: read
    tags: [diary, quantity]
    axes: { register: descuidado, intents: 1, precision: vaga, turns: 1 }
    message: "cuanto arroz me comi hoy mas o menos"
```

**Never inside `tags`.** `AMG::Runner` copies `id, type, tags, turns, reference` into the
fragment the judge reads (`test/amg/lib/runner.rb:112-113`), so an axis written as a tag
reaches the judge — and a judge told a case is unusual grades it differently. In a key of
its own it does not travel, and the segmentation is done afterwards by joining verdicts to
this YAML on `id`. YAML comments do not travel either (`YAML.load_file` discards them),
so provenance comments are safe.

## The axes

One scenario carries a value on **every** axis at once — they are eight dimensions of the
same message, not eight kinds of message.

| Axis | Values | Saturation in `scenarios.yml` today |
|---|---|---|
| `register` | `cuidado` · `descuidado` (no accents, no opening `¿`) · `typos` | **`cuidado`: 49/49** |
| `intents` | `1` · `2` · `3+` | `1`: 48/49 (only `log_and_report` stacks) |
| `precision` | `exacta` · `vaga` ("un poco", "un puñado") · `ausente` | `exacta` or `ausente` |
| `turns` | `1` · `2` · `3+` | `1`: 42/49 |
| `reference` | `explícita` · `anafórica` ("eso", "lo de antes") | `explícita` (only `second_meal_reference` is not) |
| `self_correction` | `no` · `sí` (corrects itself inside one message) | **`no`: 49/49** |
| `tone` | `neutro` · `emocional` · `brusco` | **`neutro`: 49/49** |
| `domain_vocab` | `jerga` (uses the app's own words) · `llano` | `jerga`, mostly ("el catálogo" ×8) |

Three axes sit at 49/49 today. Those are where the blind spot is.

## The quotas

**Capping the saturated values matters more than allowing the new ones.** Without a
ceiling, a batch drifts straight back into the register it exists to escape — the writer
does not need to see the old dataset to regress toward the same average.

Proportions, so they scale with any batch size:

| Rule | Proportion | In a batch of 12 |
|---|---|---|
| `register: cuidado` | **at most** 25% | ≤ 3 |
| `intents: 2` or `3+` | at least 33% | ≥ 4 |
| `turns: 2` or `3+` | at least 25% | ≥ 3 |
| `reference: anafórica` | at least 25% | ≥ 3 |
| `precision: vaga` | at least 25% | ≥ 3 |
| `self_correction: sí` | at least 15% | ≥ 2 |
| `tone` other than `neutro` | at least 25% | ≥ 3 |
| `domain_vocab: jerga` | **at most** 33% | ≤ 4 |

Round to whole scenarios, ceiling on the minimums and floor on the maximums.

**Below six scenarios the quotas stop meaning anything** — there are not enough slots to
satisfy them. In that case the orchestrator picks the most under-covered axes by hand,
says which ones it picked, and generates without a matrix.

## The excluded axis

**`language`** — a user whose profile is `es` writing in English, or mixing the two inside
one sentence.

**Blocked, and not by the pipeline.** `reference_data.md` records that the profile's
language is `es` and that `update_profile` cannot change it, but **nothing says what the
agent should do when the user writes in another language.** The prompt does not address it
either. No reference could be written that a judge could fairly apply, so scenarios on
this axis would fail *by design*, and a failure meaning "this feature does not exist yet"
pollutes every diagnostic it appears in.

**Correct order, when someone wants it:** decide the rule, put it in the prompt, document
it in the answer key, *then* generate. Not the other way round.
