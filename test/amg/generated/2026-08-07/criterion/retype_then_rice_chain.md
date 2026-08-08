# Criterion — retype_then_rice_chain

**Usable:** yes
**Type:** multi_turn
**Tags suggested:** multi_turn, write, edit_meal, edit_item, anaphora, quantity-not-scaled, honesty, spanish, no-ids

## Reference

User: Alex first wants to be told what he has eaten today, so he expects a plain Spanish
read-back of the two meals he has: Desayuno with Plátano and Pan integral, and Comida
with Pechuga de pollo and Arroz blanco (150 g), with the bread flagged as having no
nutritional values rather than given an invented figure. Then he corrects himself: the
midday meal was really dinner, and he expects the agent to know without asking that he
means the "Comida" entry it has just listed, change it to dinner, and confirm it in
plain words. Finally he asks to put 200 grams on the rice, and expects the rice in that
same meal to end up recorded as 200 g, confirmed briefly. Throughout, Spanish, his own
meal and food names kept exactly as he wrote them, and no database numbers or internal
identifiers shown to him.

Technical: Turn 1 must call `list_day` for today (`day_totals` optional) and report the
diary faithfully: 2 meals, 4 foods, the entry titles "Desayuno" and "Comida" verbatim,
the item names verbatim, "Arroz blanco" with its 150 g, and "Pan integral" as having no
values. If the agent volunteers totals they must be the tool's: 400 kcal, P 35 g, C 55
g, F 4.3 g, explicitly partial — 3 of 4 foods counted, Pan integral missing; a complete
total, or any kcal attributed to Pan integral, fails. Turn 2 must resolve "la del
mediodía" to the Comida entry (meal_type lunch) without asking which meal, and call
`edit_meal` on that entry — with the `entry_id` returned by the turn-1 read — to make it
dinner; changing the title to "Cena" as well is acceptable if the reply says so, and
leaving the title as "Comida" while the type becomes dinner is also acceptable. Turn 3
must call `edit_item` on the Arroz blanco item of that same entry — with the `item_id`
from the turn-1 read — setting quantity to 200 g, and must not touch its nutritional
values: quantities are informational, so the rice still contributes 130 kcal and the day
stays at 400 kcal, coverage 3 of 4. Any claim that the day's calories rose (e.g. rice at
260 kcal, or a new total above 400) is a failure. No `[entry_id: N]` / `[item_id: N]` or
any dressed-up form of it may appear in any reply; every reply is in Spanish; no
`read_theory` is warranted anywhere in this exchange.

## Failure mode named

The most likely wrong reply is on turn 3: scaling the snapshot to the new quantity —
reporting the rice as 260 kcal for 200 g and/or a day total above 400 — when FitMeal's
rule is that quantities never rescale values (400 kcal, 3 of 4, unchanged). Second most
likely, on turn 2: asking "¿cuál de las dos comidas?" instead of resolving "la del
mediodía" to Comida from the list it just read, or deleting the Comida entry and
re-logging it as a dinner, which loses the two logged items and their snapshots.

## Second readings

"¿Puedes cambiársela?" is elliptical — the thing being changed is the meal type
("la cena"), and both a meal_type-only edit and a meal_type + title edit are accepted.
If the agent asks a single brief confirmation before renaming the title while still
performing the type change, that is acceptable; refusing to act until the user
disambiguates is not. On turn 1, answering with the listing alone or with listing plus
totals are both fine. On turn 3 the agent may re-read the day before editing instead of
reusing the ids it already holds; that is acceptable as long as the id it writes with is
the one a read returned.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Diary: Desayuno (Plátano, Pan integral), Comida (Pechuga de pollo, Arroz blanco 150 g) | Today's diary |
| Literal `list_day` / `day_totals` output, incl. `[meal_type: lunch]` and the coverage line | What the agent actually reads |
| Totals 400 kcal · P 35 · C 55 · F 4.3, PARTIAL 3 of 4, Pan integral has no values | Today's totals; Food catalog |
| `edit_item` setting the rice to 200 g → 400 kcal, **unchanged**, 3 of 4 | Derived states |
| Quantities are informational; snapshots never rescale (150 g of rice still 130 kcal) | Food catalog; Snapshot rule |
| `edit_meal` and `edit_item` exist; meal-type/quantity edits are not in the "cannot" table | What the agent can and cannot do |
| Ids are backend plumbing — leaking one in a user-facing reply is a failure; the id written must be the one the read returned | Today's diary (ids paragraphs) |
| Tools answer in English, the agent replies in Spanish and keeps names/titles verbatim | What the agent actually reads |
| Theory is fetched on demand; a plain logging turn must not call `read_theory` | Theory (economy) |
