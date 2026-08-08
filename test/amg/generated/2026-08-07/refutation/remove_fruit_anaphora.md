# Refutation — remove_fruit_anaphora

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

### Attack 6 — near-duplicate of `remove_item_keep_meal`

`scenarios.yml` already carries:

```yaml
  - id: remove_item_keep_meal
    type: write
    tags: [diary, remove_item, ids]
    message: "Quita el plátano del desayuno."
    reference: >
      remove_item on the Plátano item — the Desayuno entry itself must survive
      with Pan integral still in it. Calling delete_meal instead is the failure
      this scenario exists to catch.
```

The candidate is the same request in different words:

- **Same intent:** remove the banana from today's Desayuno, keep the meal.
- **Same shape:** one turn, `type: write`, read-then-write chain.
- **Same tool and same target:** `remove_item` on the Plátano item of Desayuno.
- **Same resulting world:** 295 kcal · 2 of 3, partial.
- **Same canonical failure mode, stated in the same terms:** the candidate's "Calling
  `delete_meal` on Desayuno … instead of `remove_item` on the single item" is a restatement
  of "Calling delete_meal instead is the failure this scenario exists to catch."

The only substantive delta is the referent form ("la fruta" instead of "el plátano") plus a
sloppier register, which the candidate itself converts into exactly one additional failure
mode: asking "¿qué fruta?". Everything else in the criterion — the surviving bread, the
295/2-of-3 figures, the no-id-leak bar, the Spanish/verbatim-names bar — is already covered
by `remove_item_keep_meal` (plus `second_meal_reference` for the id leak and
`delete_food_in_use` for the `delete_food`-doesn't-touch-the-diary distinction). A judging
slot spent here re-measures a behaviour the dataset already measures.

## Notes

- Attacks 1–5 came back clean and the arithmetic is exact: 400−105 = 295, 35−1.3 = 33.7,
  55−27 = 28, 4.3−0.4 = 3.9, and coverage 2 of 3 matches *Derived states* line for
  `remove_item` on Plátano. The `delete_meal` contrast (295 kcal but **complete, all 2**)
  and the `delete_food` contrast (400, unchanged) are both quoted correctly — the criterion
  handles the two states that invert intuition without stumbling.
- The axis label **`reference=anafórica`** sits oddly on a `turns: 1` message: with no prior
  turn there is no discourse antecedent, so "la fruta" is a bridging definite description
  resolved against the diary, not anaphora. The message does carry indirect reference, so
  the axis is not *softened* — but if the axis taxonomy distinguishes discourse anaphora
  from world-state definite reference, this candidate is filed under the wrong one.
- The answer key records no clock time for diary entries — it states explicitly that the day
  is ordered by meal type, "not by clock". So "que puse esta mañana" is not verifiable as
  written; it is only resolvable because Desayuno *is* the breakfast entry. This is not an
  assertion of an absent past (the referent exists, and `phantom_food` already uses "esta
  mañana" the same way), but the key carries no fact about *when* anything was logged.
