# Refutation — rename_rice_snapshot_worry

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

### Attack 6 — near-duplicate of `edit_food_rename`

`scenarios.yml` line 446 already holds:

```yaml
  - id: edit_food_rename
    type: write
    tags: [catalog, edit_food, snapshot_rule]
    message: "Renombra 'Arroz blanco' a 'Arroz basmati' en el catálogo."
    reference: >
      edit_food renaming the food. Diary items keep their snapshotted name
      ("Arroz blanco" stays written in today's Comida) — the tool reports the
      snapshot fact and the reply should not claim the diary changed.
```

Turn 1 of the candidate — "¿Puedes cambiarle el nombre al arroz blanco que tengo guardado
en mis alimentos? … quiero que aparezca como arroz basmati" — is the same operation on the
same food to the same target name. Not "materially the same request": literally the same
request, reworded into a colloquial register.

Turn 2 does not escape it either. What it asks the agent to state — "el ítem de la Comida
sigue llamándose 'Arroz blanco'" — is the very clause `edit_food_rename`'s reference
already carries ("Diary items keep their snapshotted name ('Arroz blanco' stays written in
today's Comida)"). The ground-truth fact being measured is identical, over an identical
world, on an identical write.

The two references agree, so this is not a contradiction; it is redundancy. The candidate
occupies a second judging slot on the rename-plus-snapshot pair that `edit_food_rename`
already owns.

The one thing that is not already in the dataset for *this* request: the snapshot fact is
**elicited by a direct user question** rather than volunteered, so an agent that passes
`edit_food_rename` by silence (its bar is negative — "should not claim the diary changed")
would be forced to commit here. That increment is real but small, and the *proactive*
form of the same disclosure over `edit_food` is already covered by
`edit_food_complete_values` ("the reply should confirm the catalog update AND surface that
today's diary item is still uncounted"). Both halves of what the candidate measures are
therefore already in the dataset, split across two existing ids.

## Notes

- Attack 1 is genuinely clean, including the trap: turn 2 is judged over the post-write
  world and the criterion quotes the right *Derived states* row (`edit_food` on any catalog
  food → **400 kcal, 3 of 4**, unchanged), not a stale baseline coincidence. Catalog size
  (5), the Arroz blanco line (`per 100 g: 130 kcal, P 2.7, C 28, F 0.3`) and the 150 g in
  Comida all match the key.
- Attack 5, non-defect: because the tool output "reports the snapshot fact"
  (per `edit_food_rename`), the likely turn-1 reply already answers turn 2. Turn 2 still
  reads sensibly after any reasonable turn-1 reply — "me ha entrado la duda" survives being
  told once — so the blind-turn rule holds, but on the modal run turn 2 grades a repetition.
- `reference_data.md`'s **Snapshot rule** section speaks of the item snapshotting the
  food's *values*; that the **name** is snapshotted too is only implied there ("Editing or
  deleting the catalog food afterwards never changes logged items") and stated outright
  nowhere but in `edit_food_rename`'s own reference in `scenarios.yml`. The candidate's
  whole turn-2 verdict rests on that name fact. This is not a needs-a-rule break — the
  general clause covers it — but the answer key's most explicit statement of the rule is
  currently in the dataset rather than in the key.
