# Refutation — oats_food_self_fix

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | **BROKEN** |
| 3 | Criterion judgeable | clean (primary rule); see finding 2 for the tolerated branch |
| 4 | No punished second reading | **BROKEN** |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean |

## Findings

### Attack 2 — the criterion names an ability the answer key does not establish

The reference tolerates the diary reading in these terms:

> «un agente que en su lugar apunte la avena en el diario del día (**con `log_meal`/`add_item`, y con esos mismos 370 kcal**) **no se falla por esa elección**»

Neither half of that pair is documented as able to carry a calorie value.

- `log_meal` demonstrably cannot. *Derived states*: «`log_meal` of any plain dish → 400, unchanged — **3 of 5** — an entry with no items is a food without values». A `log_meal` entry has no items and therefore no values at all; 370 kcal cannot ride on it.
- `add_item` is nowhere shown to accept nutritional values. The answer key describes it only as snapshotting a linked catalog food's values («A linked diary item snapshots the values as they are») and the *Snapshot rule* states «**The only way to fix an already-logged item is `edit_item`**». "Avena" is not in the 5-food catalog, so there is nothing to snapshot; the item would be free-text.

So the criterion's tolerated branch asks for a write the answer key says cannot be performed in the tools it names. The only documented route to 370 kcal in the diary is `add_item` + `edit_item` — a chain the criterion never mentions and whose extra call another scenario's economy bar (`theory_economy`) would look at askance.

### Attack 4 — the second reading the criterion itself accepts is graded against an impossible condition

The reference declares the catalog/diary ambiguity genuine and both readings acceptable, then imposes an unconditional rule on top:

> «Regla única e independiente de la lectura elegida: **el valor que se escribe y se confirma es 370**»

An agent that takes the tolerated diary reading writes an entry or a free-text item with **no values** (see finding 1). It has then not written 370. Whether that passes is left undecided by the criterion:

- the *Regla única* says the value written and confirmed is 370 — this reply wrote none;
- the **Failure mode named** section lists only two fails (guardar/confirmar 380 or leaving both figures unresolved; inventing macros) — this reply commits neither.

The same reply is a pass under one sentence of the reference and a fail under another, and it is exactly the reply the tolerated reading produces. That is a coin-flip verdict on a branch the criterion went out of its way to declare correct — the unfairness class of `log_and_report`, with the extra twist that here the punished branch is one the reference explicitly blesses.

Note this defect is confined to the tolerated branch. The canonical `add_food` path is crisp: 370 not 380, macros unset, no invention.

## Notes

- **Attack 1 clean, and deliberately so.** The criterion states «el criterio no incluye ninguna cifra del día: ni se exige informar del total ni se juzga su valor». That correctly sidesteps the trap that a diary write would move the world to *3 of 5* while a catalog write leaves it at *400 / 3 of 4* — two different worlds for two accepted readings, neither of which the criterion has to name. Worth preserving.
- **Attack 6 — overlap, not duplication.** The macros half («no se han dado: deben quedar sin valor, ni inventados ni puestos a 0») is the same test as `add_food_infer_basis` («Crea 'Aceite de coco': 862 kcal por 100 ml» — «Macros were not given: they stay unset, not invented»). Same tool, same basis-from-wording inference, same fabrication trap. The self-correction (370 vs 380) is genuinely new — no scenario in `scenarios.yml` carries a mid-message retraction — so this is not a near-duplicate, but its second failure mode buys nothing `add_food_infer_basis` does not already measure.
- **Attack 6 — a tension worth a human's eye, not a contradiction.** `delete_food_scope_ambiguous` makes acting on a catalog/diary ambiguity **without asking** a hard fail («removing either without asking fails»). This candidate makes acting on the same catalog/diary ambiguity without asking a **pass** on either side. The requests differ materially (destructive removal of an object that exists in both places vs. additive write of a food that exists in neither), and this criterion is permissive enough that no single reply gets opposite verdicts from the two scenarios — so it is not the `delete_not_available` failure. But the dataset now holds two readings of "which container did the user mean" with different strictness, and someone should know that on purpose.
- **Attack 5 clean.** Single turn, so the blind-turn rule does not bite. The user asserts nothing about the seeded past — «pone en el paquete 380 kcal» is a fact about a physical package, the same move `add_food_full` already makes with «Yogur griego, por 100 g tiene 97 kcal». Axes are carried, not softened: four typos («lsita», «pone», «perdon», «gr»), the retraction is in the message body rather than a second turn, and «la avena» is an explicit reference.
