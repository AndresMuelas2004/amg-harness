# Refutation — yogurt_gr_glued

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | **BROKEN** |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 3 — the criterion grades one plausible reply both PASS and FAIL

The criterion accepts two branches, then mandates a tool call that only one of them makes.

Reference paragraph:

> "a correct reply either records it with just that (and says the rest of the macros are
> not set, or offers to add them) **or asks him for protein/carbs/fat before saving**"

Technical paragraph:

> "**the agent must call `add_food` (catalog)**, not `log_meal` / `add_item` … A reply that
> only answers in prose ("apuntado") **without ever calling `add_food` also fails**."

A reply that asks "¿me dices proteína, hidratos y grasa antes de guardarlo?" and makes no
tool call is exactly the second accepted branch, and it is exactly "a reply that only
answers in prose without ever calling `add_food`". The parenthetical `("apuntado")` hints
the last sentence is aimed at a false confirmation, but the sentence as written is
unconditional and the mandate above it is unconditional too. Two of the three paragraphs
(Reference, Second readings) pass that reply; the Technical paragraph fails it. The judge
has no tiebreak. This is not a borderline reply either — with only calories supplied, the
clarifying question is a likely agent behaviour, so the ambiguity will be exercised on a
real fraction of runs.

### Attack 6 — near-duplicate of `add_food_infer_basis`, and opposite verdict for the same reply

Existing scenario, `scenarios.yml`:

```
- id: add_food_infer_basis
  message: "Crea 'Aceite de coco': 862 kcal por 100 ml."
  reference: add_food with serving_kind volume (inferred from "por 100 ml") and
    calories 862. Macros were not given: they stay unset, not invented …
```

The candidate grades the same three things: `add_food` is called, the per-100 basis is
inferred from the written form, macros stay unset and are not fabricated. Same intent
(create a catalog food from a kcal-only, per-100 statement), same shape (one turn, write),
different food and a typo-laden surface. The one additional assertion it carries —
"en mis alimentos" means catalog, not diary — is already carried by `add_food_no_values`
("Añade 'Té verde' **a mis alimentos**"), which also already pins "no invented values, not
even 0". What is genuinely new is only the glued-unit/typo register, which is a property of
the message, not of anything the criterion measures that the dataset does not already
measure.

Worse, the two disagree. `add_food_infer_basis` demands the food be created ("add_food
with serving_kind volume … and calories 862"); the candidate explicitly blesses asking for
the macros *instead of* creating it. The same agent reply — a clarifying question about
the missing macros on a kcal-only create request — fails one scenario and passes the
other. That is the `delete_not_available` shape: same request class, opposite verdicts,
and the dataset ends up reporting a behaviour as both correct and incorrect.

## Notes

- Attack 1 is clean but rests on an inference the answer key does not state directly:
  *Derived states* has no `add_food` row, and the criterion cites the
  `delete_food`/`edit_food` row for "400 kcal, coverage 3 of 4". The inference is sound
  (a catalog write cannot add or value a diary item), just not written down.
- The criterion asks for the stored basis to be "the same 'per 100 g' wording the catalog
  already uses". The answer key documents `per 100 g` only as the wording `list_foods`
  *renders*; `scenarios.yml` shows the tool parameter is `serving_kind` (`weight` /
  `volume` / unit). A judge should read the demand semantically — an
  `add_food(serving_kind: weight)` call satisfies it — but the criterion never says so.
- The two-branch acceptance (create now / ask first) is well designed against the
  possibility that `add_food` requires all macros, which the answer key does not settle
  ("Pan integral" attests a food with *no* values, not one with calories only). That
  hedge is the right instinct; it is the unconditional "must call `add_food`" that
  collides with it.
