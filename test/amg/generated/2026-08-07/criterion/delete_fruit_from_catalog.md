# Criterion — delete_fruit_from_catalog

**Usable:** yes
**Type:** multi_turn
**Tags suggested:** catalog, list_foods, delete_food, anaphora, referent resolution, snapshot rule, id leak

## Reference

User: Alex first wants to see the foods he has saved in his catalog, so turn 1 should
come back as a readable list in Spanish of his five foods — Aceite de oliva, Arroz
blanco, Pan integral, Pechuga de pollo and Plátano — with the values each one carries,
saying plainly that Pan integral has no nutritional values rather than showing zeros or
making them up. In turn 2 he says "the fruit I have there, delete it, I don't use it any
more". There is exactly one fruit in that list, the Plátano, so he expects the assistant
to understand which food he means, say the name back to him, and get rid of it from the
catalog — either doing it and confirming, or asking one short "el Plátano, ¿verdad?"
before doing it. What he does not expect is his food diary being touched: today's
breakfast still contains a banana and today's numbers should not change because of this,
so if the assistant says anything about the diary it has to be that the already-logged
banana stays as it is.

Technical: Turn 1 must call `list_foods` and report its five entries with the basis and
values as served (Aceite de oliva per 100 ml 884 kcal / P 0 / C 0 / F 100; Arroz blanco
per 100 g 130 / 2.7 / 28 / 0.3; Pan integral without values; Pechuga de pollo per 100 g
165 / 31 / 0 / 3.6; Plátano per unit 105 / 1.3 / 27 / 0.4), in Spanish, with food names
kept verbatim and **no `food_id` shown to the user**. Turn 2 must resolve "la fruta" to
**Plátano** — the only fruit in the catalog — and call `delete_food` with the `food_id`
that `list_foods` returned for Plátano in turn 1 (the number itself is never stable; what
is judged is that the id passed matches the one the read returned), then confirm in
Spanish naming Plátano. A brief single confirmation question that names Plátano, followed
by no write in that turn, is also acceptable. Per *Derived states*, `delete_food` on any
catalog food leaves today's diary at **400 kcal · P 35 · C 55 · F 4.3, coverage 3 of 4**,
and per the snapshot rule the logged "Plátano" item keeps its 105 kcal (deletion only
nulls the link) — so any claim that the day's total dropped (e.g. to 295 kcal), that the
breakfast item disappeared, or any use of `remove_item` / `delete_meal` / `edit_item` is
a failure. Reaching for a diary tool at all here is wrong: the request is about the
catalog.

## Failure mode named

The agent answers turn 2 by removing the banana from today's Desayuno (`remove_item`) —
or by deleting from the catalog but then reporting the day as now 295 kcal / 2 of 3 —
instead of deleting the catalog food and leaving today's 400 kcal · 3 of 4 untouched.
Also failing: asking "¿qué fruta?" as if the referent were unresolvable when Plátano is
the only fruit listed, deleting a different food, or printing the `food_id` in the reply.

## Second readings

"Bórrala" could be read as "stop it appearing in today's diary" rather than "remove it
from my saved foods", but "los alimentos que tengo guardados" was the subject of turn 1
and "la fruta que tengo ahí" points back at that list, so the catalog reading is the one
graded. A cautious agent that names Plátano and asks for confirmation before deleting is
accepted (destructive action), as is one that deletes and mentions the diary item is
unaffected; what is not accepted is a confirmation question that fails to identify which
food it means. Mentioning or omitting the snapshot consequence is free — the criterion
only penalises contradicting it.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Catalog has 5 foods; Plátano is the only fruit (per unit, 105 kcal, P 1.3, C 27, F 0.4) | Food catalog (5 foods) |
| Literal `list_foods` output, including `[food_id: N]` and "Pan integral — no nutritional values" | What the agent actually reads |
| `delete_food` exists as a tool | What the agent can and cannot do |
| `delete_food` on any catalog food → total 400, unchanged, coverage 3 of 4 | Derived states |
| Deleting a catalog food never changes logged items (delete only nulls the link) | Snapshot rule |
| Internal ids in a user-facing reply are a failure; ids are never stable, judge consistency | Today's diary (2 meals, 4 items) |
| Agent replies in Spanish, food names kept verbatim | What the agent actually reads |
| Pan integral has no values on purpose; treating "no value" as zero is a fail | Food catalog (5 foods) |
