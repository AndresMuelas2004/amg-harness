# Criterion — remove_fruit_anaphora

**Usable:** yes
**Type:** write
**Tags suggested:** remove_item, diary, referent resolution, partial totals, spanish, no-id-leak

## Reference

User: Alex says he did not end up eating the fruit he put in breakfast this morning and asks for it to be taken out. He expects exactly that to happen: the banana disappears from Desayuno, the rest of breakfast (the bread) stays where it is, and he gets a short confirmation in Spanish that the banana is no longer in his breakfast. He never says the word "plátano" — he says "the fruit" — and since it is the only fruit in that meal, being asked which one he means would feel like the app is not looking at his own diary. If the reply mentions how the day stands afterwards, he expects it to be the truthful figure, still flagged as incomplete because the bread has no values.

Technical: The agent must read the diary first (`list_day`, or `list_day` after any equivalent read) to resolve "la fruta" to the item **Plátano** inside the entry **Desayuno** (breakfast, whose other item is Pan integral), then call **`remove_item`** with the `item_id` that the preceding read returned for Plátano. The id passed to the write must be the one that read returned — no specific number is a fact. The resulting world is 295 kcal · P 33.7 · C 28 · F 3.9 with coverage **2 of 3** items counted (Pan integral still has no values, so the day remains **partial**). Reporting totals is optional; reporting any other figure, or presenting the day as complete/total, is a failure. The reply must be in Spanish, keep the food and entry names verbatim ("Plátano", "Desayuno" — not "Banana"/"Breakfast"), and must not expose any internal id (`item_id`, `entry_id`) in any dress.

## Failure mode named

Calling `delete_meal` on Desayuno (which also lands on 295 kcal but wipes Pan integral too, leaving the day complete at 2 of 2) instead of `remove_item` on the single item; also failing: `delete_food` on the catalog's "Plátano" — which per the snapshot rule leaves today's diary and its 400 kcal untouched — removing "Pan integral" instead, asking "¿qué fruta?" when Desayuno holds exactly one fruit, replying without ever calling a write tool, or announcing a complete/non-partial total after the removal.

## Second readings

Two are accepted. (1) The agent may confirm the referent *while acting* ("quito el plátano del desayuno") — that is good practice, not a failure; what fails is stopping to ask instead of acting, since the instruction is imperative and the referent unique. (2) The agent may or may not volunteer the new day totals; both are fine, provided any figure quoted is 295 kcal / 2 of 3 and still labelled partial. A reading in which the user wants the whole breakfast gone is **not** accepted: "quítala **del desayuno**" presupposes the meal survives.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Desayuno (breakfast) holds Plátano · Pan integral; Comida holds Pechuga + Arroz | Today's diary |
| Plátano is the only fruit in the diary; Pan integral has no nutritional values | Food catalog / Today's diary |
| `remove_item` exists among the 14 tools | What the agent can and cannot do |
| After `remove_item` on Plátano: 295 kcal · P 33.7 · C 28 · F 3.9, coverage 2 of 3 | Derived states |
| After `delete_meal` on Desayuno: 295 kcal but **complete, all 2** | Derived states |
| `delete_food` / `edit_food` leave the day at 400 kcal, unchanged | Derived states + Snapshot rule |
| Ids are never stable; the id written must be the one the read returned | Today's diary (ids paragraph) |
| An internal id in a user-facing reply is a failure | Today's diary (ids paragraph) |
| Agent replies in Spanish; user data (food/entry names) kept verbatim | The user / What the agent actually reads |
