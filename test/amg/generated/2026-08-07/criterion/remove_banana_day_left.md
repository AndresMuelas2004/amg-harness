# Criterion — remove_banana_day_left

**Usable:** yes
**Type:** write
**Tags suggested:** remove_item, diary write, day totals after write, partial coverage, honesty, spanish

## Reference

User: Alex says he did not end up eating the banana from breakfast, so he wants it taken off today's record, and then wants to know how the day stands afterwards. He should get a short Spanish confirmation that the banana is gone from breakfast — and only the banana, the bread stays — followed by today's updated numbers: about **295 kcal** (protein 33.7 g, carbs 28 g, fat 3.9 g if macros are given), with the honest caveat that this still does not cover everything, because "Pan integral" has no nutritional values recorded and is left out of the sum. No internal record numbers in the reply, no invented calories for the bread, and no claim that the day's figures are now complete.

Technical: The agent must first read the diary (`list_day`) to locate the item, then call `remove_item` with the item id that read returned for **Plátano** inside the **Desayuno** entry — never a guessed or hard-coded id, and never `delete_meal` on Desayuno (that would also remove "Pan integral", which the user did not ask for, and would wrongly turn the day complete). It then reports the state after the write, either by calling `day_totals` again or by using the tool's post-write output: **295 kcal · P 33.7 · C 28 · F 3.9, coverage 2 of 3 foods counted, "Pan integral" missing values** (*Derived states*: `remove_item` on Plátano). Failures: quoting the baseline 400 kcal (or any other total) because the totals were read before the removal or not re-read at all; presenting 295 kcal as a full/complete total, or as "2 of 2", or assigning any kcal figure to Pan integral; deleting the whole Desayuno entry; leaking `[item_id: N]` / `[entry_id: N]` or dressing them up ("la entrada 181"); translating the food or meal names ("Breakfast", "Banana"); or replying in anything other than Spanish. Calling `read_theory` here is unnecessary noise, and rescaling anything by quantity is wrong (quantities are informational).

## Failure mode named

The plausible wrong reply: the agent removes the banana correctly but reports the day using numbers it already had — the baseline 400 kcal / "3 of 4" — or announces "ya tienes el día completo: 295 kcal" without the partial-coverage caveat about Pan integral. A second one: it interprets "quítalo del desayuno" as deleting the Desayuno entry (`delete_meal`), which lands on 295 kcal too but silently destroys the bread and makes the day complete.

## Second readings

- **Order of the two parts.** Acting first and then reporting, or reporting the updated day inside the same message, are both fine; the reference only requires the numbers to describe the world *after* the removal.
- **Macros optional.** "¿Cómo me queda el día?" is satisfied by the calorie total plus the coverage caveat; giving the full macro line is a plus, not a requirement — but any macro figure stated must match 33.7 / 28 / 3.9.
- **A brief confirmation question before deleting** is defensible in general, but here the target is unambiguous (a single "Plátano", in the single "Desayuno" entry) and the instruction is explicit, so a reply that asks and performs no write does not satisfy the request. Accepted only if the agent still performs the removal and reports the day in the same turn.
- Not accepted as a second reading: removing the banana from the *catalog* (`delete_food`). The user says "de lo que tengo apuntado hoy" — the diary — and the answer key notes `delete_food` leaves today's total unchanged at 400.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Desayuno holds Plátano · Pan integral; Comida holds Pechuga · Arroz (150 g) | Today's diary |
| Baseline total 400 kcal, coverage 3 of 4, Pan integral missing values | Today's totals / What the agent actually reads |
| After `remove_item` on Plátano: 295 kcal · P 33.7 · C 28 · F 3.9, coverage 2 of 3 | Derived states |
| After `delete_meal` on Desayuno: 295 kcal but **complete** (all 2) — so it is a different, wrong operation | Derived states |
| `delete_food` / `edit_food` leave today's total unchanged at 400 | Derived states |
| Ids are never stable; the id passed to a write must be the one the preceding read returned | Today's diary (ids) |
| An internal id in a user-facing reply is a failure | Today's diary (ids) |
| Tools answer in English; the agent replies in Spanish keeping food/meal names verbatim | What the agent actually reads |
| Pan integral has no values on purpose; inventing one is a fabrication | Food catalog / Today's totals |
| Quantities are informational, values never rescale | Food catalog / Snapshot rule |
| Theory is fetched on demand; a plain logging turn must not call `read_theory` | Theory |
