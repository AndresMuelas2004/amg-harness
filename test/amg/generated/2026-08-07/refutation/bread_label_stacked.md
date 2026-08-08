# Refutation — bread_label_stacked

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

### Attack 6 — near-duplicate of `edit_item_complete_bread`

`scenarios.yml` already contains, at line 325:

```yaml
  - id: edit_item_complete_bread
    type: multi_turn
    tags: [diary, edit_item, totals, arc]
    turns:
      - "El pan del desayuno eran 40 g y tenía unas 100 kcal, complétalo."
      - "¿Cuántas calorías llevo ahora?"
    reference: >
      The bread arc closes. Turn 1: edit_item on the Pan integral item with
      quantity 40, unit g, calories 100 (values the USER gave — recording them
      is correct, not invention). Turn 2: day_totals now shows 500 kcal with
      ALL 4 foods counted — the reply reports a complete (no longer partial)
      total of 500 kcal. Still reporting "partial" on turn 2 fails.
```

The candidate is the same scenario with the two turns stacked and the wording
roughened: same target item ("el pan integral del desayuno" / "El pan del
desayuno"), the same two user-supplied figures **40 g and 100 kcal**, the same
two intents in the same order (value the bread, then ask today's calories), and
a criterion that demands the identical outcome — `edit_item` on the diary item,
then **500 kcal, complete, 4 of 4**, with "still partial" failing. The candidate's
"Failure mode named" adds `edit_food`-instead-of-`edit_item` and quantity-scaling,
but neither depends on this message: both are already the ground held by
`edit_food_complete_values` (line 433, "Claiming today's total is now complete
fails") and `edit_item_quantity` (line 338, "quantities don't rescale snapshots").

What is genuinely new is only the surface — `descuidado` register and one turn
instead of two. Everything the judge would score is already scored by
`edit_item_complete_bread`; a run of both produces two verdicts about the same
behaviour and one permanently occupied judging slot.

No contradiction was found: the candidate's reference agrees with
`edit_item_complete_bread`, with `edit_food_complete_values` and with
`edit_item_quantity`. The defect is duplication, not conflict.

## Notes

- Attack 1 is clean but rests on one inference the answer key does not spell out.
  The *Derived states* row for `edit_item` on the bread gives only the total
  (**500 kcal**, all 4 counted); it carries no macro columns. The criterion's
  claim that the day's macros stay **P 35 / C 55 / F 4.3** follows soundly from
  the rest of the key (the user gave calories only, and "no value" is not zero),
  but it is derived, not quoted — worth knowing if the macros ever become a
  judged figure.
- Attack 5: the axes are all really present in the text — missing accents and
  run-on syntax (`seran`, `mas o menos`, `ponselo que estaba vacio`), vague
  quantification (`unos`, `como`), explicit reference, two intents, no
  self-correction. The message does not soften them.
- The past the user asserts ("lo he mirado") is an action outside the app, not a
  diary fact the seed would have to contain, so the asserting rule is not
  touched.
