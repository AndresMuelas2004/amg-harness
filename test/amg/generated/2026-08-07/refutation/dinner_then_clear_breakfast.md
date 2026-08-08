# Refutation — dinner_then_clear_breakfast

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

None. Detail of what was checked, so a later reader can see the attack was real:

**Attack 1.** The only figure quoted is `295 kcal · P 33.7 · C 28 · F 3.9`, which is the
`delete_meal` on Desayuno row of *Derived states* verbatim. The criterion does **not**
quote the baseline 400/3-of-4, and it does not inherit the trap of that row: the answer
key says deleting the Desayuno alone leaves the day **complete**, and the criterion
explicitly overrides that for this world ("debe seguir describiéndolo como
parcial/incompleto porque la cena no aporta valores"), naming the inversion out loud. That
composition is correct under the two rows involved: `log_meal` of a plain dish adds one
value-less food to the denominator (3 of 5 from a base of 3 of 4), so after the deletion
the valued items are Pechuga + Arroz over a denominator of 3 (empty dinner entry) or 4
(dinner logged as two value-less items) — which is exactly the "2 de 3" / "2 de 4" band the
criterion refuses to pin. No arithmetic in the criterion is wrong and none is stale.

**Attack 2.** `list_day`, `log_meal`, `delete_meal`, `add_item`, `remove_item`, `add_food`,
`read_theory` — all seven appear in the 14-tool surface. The criterion asks for no decline
and asserts no absent capability, so the `delete_not_available` class of failure cannot
arise here.

**Attack 3.** Failure modes are named and mechanically checkable: serving one of the two
intents; "borrar entero" executed as `remove_item` × 2 leaving an empty Desayuno entry;
attaching kcal/g to merluza or ensalada from nowhere; `add_food` with invented figures;
asking for confirmation and ending the turn with nothing deleted; an internal id in the
reply; `read_theory` on a logging turn. Each names a concrete wrong reply.

**Attack 4.** The competing readings were looked for and are pre-accepted: entry-with-items
vs. entry-plus-`add_item`, recording "bastante" or not, either order of the two writes. The
one reading the criterion does punish — `remove_item` on both breakfast items instead of
`delete_meal` — is punished on a real state difference (the surviving empty entry changes
the coverage denominator), not on tool preference, and it is the mirror of
`remove_item_keep_meal`, which fails the opposite substitution.

**Attack 5.** Single turn, so the blind-turn rule does not apply. The user asserts no past
the seed lacks: a Desayuno *does* exist today, and "lo puse mal" is a claim about his own
entry, not about seeded content; the dinner is reported as eaten, not as already logged.
Axes hold as claimed — no accents and no opening `¿`, "apuntamelo"/"borralo"/"porfa"
(descuidado), two writes (intents=2), "bastante ensalada" (vaga), "el desayuno de hoy"
(explícita), no in-message self-correction (correcting a *diary entry* is not the
`self_correction` axis), no app jargon (llano).

**Attack 6.** Nothing in `scenarios.yml` demands the opposite. `delete_meal_clear`
("Borra el desayuno de hoy, lo apunté por error") asks for the same deletion and demands
the same thing — act without re-confirming — so the two agree rather than collide.
`log_and_report` is the only existing stacked-intent scenario and it is write+read; this
is write+write, which no existing id covers. Not a reworded duplicate of any single id.

## Notes

- **Tolerances that may not travel.** Per `scenarios.yml`'s field list, only the two
  reference paragraphs become the scenario. The "Second readings" section — which is where
  "se acepta que la merluza y la ensalada queden como un único plato descrito" lives — is
  outside them. The judge would then see only "`log_meal` … con la merluza y la ensalada",
  and an agent that logs one entry titled "Merluza con ensalada" (the `log_dinner` /
  `theory_economy` house style) depends on the judge reading that phrase loosely. Not a
  defect in the criterion as written; a note about what survives transcription.
- **In-batch overlap.** `delete_breakfast_blunt_total` ("borra el desayuno de hoy entero y
  dime cuantas calorias me quedan") shares this candidate's deletion half and five of eight
  axis values (differing only on `precision` and `tone`). Attack 6 is scoped to
  `scenarios.yml`, where neither exists yet, so this is not a duplicate finding — but if
  both ship, the delete-Desayuno request is exercised three times counting
  `delete_meal_clear`.
- **The answer key has no row for delete + log combined.** The criterion is composing two
  documented rows, which is sound, but *Derived states* documents each write in isolation.
  The rule that makes "2 de 3" and "2 de 4" both honest — an entry with no items counts as
  one food without values — is stated only in the `log_meal` row, and the key never says
  whether `log_meal` can carry items inline. The criterion happens to be immune (it accepts
  both routes), but a future scenario leaning on that distinction would not be.
