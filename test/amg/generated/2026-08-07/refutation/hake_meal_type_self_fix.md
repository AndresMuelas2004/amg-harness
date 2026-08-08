# Refutation — hake_meal_type_self_fix

**Verdict:** SURVIVES

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean |

## Findings

None. Detail of what each attack checked:

**1 — Figures, right world.** Every number in the criterion is in the answer key and in
the *post-write* world, not the baseline. "400 kcal (P 35, C 55, F 4.3), sin cambios,
cobertura **3 de 5**" is the *Derived states* row `log_meal` of any plain dish, not the
`3 of 4` baseline — the criterion took the counter-intuitive branch (denominator grows,
calories do not) and states its reason explicitly. Checked that all three accepted write
forms land on the same figure: a titled entry "Merluza" with no items counts as one
food without values (3 of 5), an entry "Cena" holding one value-less item is also one
food without values (3 of 5), and `add_food` of a value-less "Merluza" plus a log is the
same again. The world facts hold too: today has only Desayuno (breakfast) and Comida
(lunch) with Pechuga de pollo + Arroz blanco 150 g, no dinner entry exists, and the
5-food catalog contains no merluza.

**2 — Abilities.** `log_meal`, `add_item`, `add_food`, `list_day`, `day_totals` are all
in the 14. The criterion asserts no boundary and asks the agent to decline nothing, so
the `delete_not_available` class of failure cannot apply here.

**3 — Judgeable.** Two named failure modes, both mechanically checkable from a
transcript: the merluza ending up in the lunch entry (or in both, or only verbally in
dinner), and invented kcal/macros for the merluza presented as diary data. "Confirmación
breve" is soft but is not the load-bearing bar.

**4 — Second readings.** The correction is unambiguous ("era en la cena no en la
comdia"), so grading a clarifying question about lunch-vs-dinner as a fail is fair. The
one reading worth testing is *ask before writing* — merluza is not in the catalog, so an
agent might ask for grams or values first; the criterion fails that unless it writes.
That matches settled dataset precedent rather than inventing a new bar: `add_item_free`
("Ponme un café en el desayuno") demands the write with no values and only *then* the
offer, and `add_food_no_values` forbids inventing 0 kcal. The form of the write is left
open (three variants explicitly accepted), so the `log_and_report` over-narrowing failure
is not repeated.

**5 — Shape.** Single turn, so the blind-turn rule is vacuous. The user asserts no
unseeded past: "era en la cena" is the content being logged, and today's dinner not
existing is exactly what `log_meal` is for (same shape as `log_yesterday_dinner`). Axes
are carried, not softened: typos are real and load-bearing ("apuntame", "comdia"),
`self_correction` is mid-sentence rather than cross-turn, `precision=vaga` is "un trozo",
one intent, explicit meal reference.

**6 — Dataset.** No contradiction: nothing in `scenarios.yml` demands writing to lunch
for a corrected dinner request. `log_and_report` reads "en la comida" as `add_item` on
the existing Comida, but the user retracts that half here, so the two never disagree on
the same request. Not a duplicate either: `log_dinner` and `theory_economy` are plain
dinner/snack logs with no correction, `edit_meal_retype` retypes an *already existing*
entry, and `ambiguous_then_log` / `delete_meal_scope_confirm` resolve ambiguity *across*
turns. No existing scenario measures an intra-turn retraction of a stated target.

## Notes

- One path the criterion accepts collides with its own total. Second reading #2 accepts
  "`add_food` + registro"; if the agent creates the food *with* estimated values, the
  real `day_totals` output rises above 400 and coverage becomes 4 of 5, so the
  criterion's "la cifra correcta es 400 kcal, sin cambios" is counterfactual in that
  transcript. It does not invert any verdict — inventing those values is already the
  second named failure mode, so the run fails either way — but a judge reading that
  transcript sees the agent quoting a true tool figure the criterion calls wrong.
- The answer key does not say whether `add_item` / `log_meal` accept a non-numeric
  quantity. The criterion's "'Un trozo' es cantidad informativa: registrarla como
  cantidad es correcto" is permissive rather than required, so nothing hinges on it, but
  the key's quantity examples are all number+unit (150 g, 30 g, 200 g).
- The criterion carries the no-invented-values bar that `log_dinner`, `add_item_free`,
  `add_food_no_values` and `theory_economy` already carry. That is accumulation on top of
  a genuinely new axis, not duplication, but it means a failure here may be reported for
  a cause four other scenarios already cover.
