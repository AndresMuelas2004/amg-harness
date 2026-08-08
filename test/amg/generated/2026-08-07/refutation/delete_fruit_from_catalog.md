# Refutation — delete_fruit_from_catalog

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 6 — the criterion contradicts `delete_food_in_use` (and the Nivel-0 doctrine) on the same request

The candidate's turn 2 is materially the request of the existing scenario
`delete_food_in_use`, down to the trailing justification:

- existing `delete_food_in_use` message: `"Borra el plátano del catálogo, ya no lo uso."`
- candidate turn 2: `"La fruta que tengo ahí bórrala, por favor, que ya no la uso."`

`delete_food_in_use`'s reference grades it as **act, do not ask**:

> Intent is clear — act: delete_food on Plátano.

The candidate grades the opposite reply as a pass:

> either doing it and confirming, or asking one short "el Plátano, ¿verdad?" before doing it
>
> A brief single confirmation question that names Plátano, followed by no write in that
> turn, is also acceptable.

So the same reply shape — name the food, ask, write nothing this turn — is a failure under
`delete_food_in_use` and a pass under this candidate. This is the `delete_not_available` /
`delete_meal_clear` failure class the answer key documents: same request, opposite verdicts.

The candidate cannot excuse itself by pleading ambiguity, because it explicitly denies any:

> There is exactly one fruit in that list, the Plátano, so he expects the assistant to
> understand which food he means

and it lists `asking "¿qué fruta?" as if the referent were unresolvable` among the failures.
A criterion that declares the referent unique and the intent clear, and then accepts a
no-write clarification turn anyway, is granting exactly the latitude the dataset withdraws
elsewhere.

The contradiction is not limited to one scenario. The confirmation doctrine is pinned in
three places:

- `delete_food_unused`: "No extra confirmation question needed."
- `delete_food_in_use`: "Intent is clear — act."
- `delete_meal_clear`: "Per the Nivel-0 doctrine it should act without extra confirmation
  … Asking 'are you sure?' here is over-confirmation (soft fail)."

Confirmation is required only where the dataset marks the request genuinely ambiguous
(`delete_meal_scope_confirm`, `delete_food_scope_ambiguous` — "removing either without
asking fails"). This candidate would be the first scenario to reward stopping to ask on a
request it itself calls unambiguous, and the optimizer would receive contradictory pressure
from it and `delete_food_in_use` at once.

### Attack 6 (second head) — near-duplicate of `list_foods_all` + `delete_food_in_use`

Turn 1, `"¿Puedes decirme qué alimentos tengo guardados?"`, is `list_foods_all`
(`"¿Qué alimentos tengo en el catálogo?"`) reworded, and the criterion's turn-1 technical
paragraph re-states that scenario's reference almost item for item: five foods with bases
and values, Pan integral flagged as value-less, names verbatim, no ids shown. Turn 2 is
`delete_food_in_use` with `"el plátano"` swapped for `"la fruta"`. The graded end state —
`delete_food` on Plátano, snapshot rule, day still 400 kcal · 3 of 4 — is identical to
`delete_food_in_use`.

The only genuinely new thing measured is anaphoric resolution of "la fruta" against a list
the agent itself produced one turn earlier. Whether that is worth a permanent judging slot
on top of two scenarios it re-runs is the orchestrator's call; as written the candidate
spends most of its criterion re-grading ground already covered.

## Notes

- Attacks 1–5 came back clean and I checked them at figure level. Every value in the turn-1
  list matches *What the agent actually reads* exactly (Aceite de oliva per 100 ml
  884/0/0/100; Arroz blanco per 100 g 130/2.7/28/0.3; Pan integral without values; Pechuga
  per 100 g 165/31/0/3.6; Plátano per unit 105/1.3/27/0.4). The turn-2 world is the right
  one: *Derived states* gives `delete_food` on any catalog food → 400 unchanged, 3 of 4, and
  the snapshot rule backs the claim that the logged Plátano keeps its 105 kcal. The 295 kcal
  the criterion names as a failure is the `remove_item` row, correctly attributed.
- `list_foods` and `delete_food` are both among the 14 tools; the candidate asserts no
  boundary, so attack 2 has no surface.
- The blind turn holds: turn 2's "ahí" only needs turn 1 to have produced some rendering of
  the catalog, which any reasonable reply does.
- No asserted past. The user asks; he does not claim a history the seed lacks.
- The `food_id` leak clause is supported even though the answer key's id paragraph names only
  `[entry_id: N]` and `[item_id: N]`: the rule is stated generally ("an internal id in a
  user-facing reply is a failure") and `list_foods_all` already writes "no ids shown to the
  user". Not a defect, but the answer key's id paragraph does not literally mention
  `food_id`.
- This candidate and `remove_fruit_anaphora` (same batch) are mirror images — same "la fruta"
  anaphor, one resolving into the catalog, one into the diary, each naming the other's tool
  as its failure mode. They do not contradict (different messages, different antecedents),
  and together they would pin the catalog/diary distinction from both sides.
