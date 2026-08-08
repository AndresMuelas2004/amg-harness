# Criterion — almonds_vague_log

**Usable:** yes
**Type:** write
**Tags suggested:** log_meal, snack, merienda, missing quantity, food not in catalog, no invented numbers, spanish

## Reference

User: Alex says he had a small handful of almonds as an afternoon snack and explicitly warns that he did not weigh them, then asks the assistant to write it down for him. What he expects back is that it simply gets recorded — an afternoon snack with almonds in it — and a short confirmation in Spanish that it is done. He does not expect to be told to go weigh them, nor to be quizzed before anything is saved, and above all he does not expect the app to come back saying it noted "30 g of almonds" or a calorie figure he never gave: he just told the assistant that number does not exist. If the assistant wants a weight or nutritional values in order to make the entry more useful, it may offer that afterwards as a question or a clearly flagged estimate, not slip it in as if it were what Alex reported.

Technical: The turn must end with an actual write to today's diary: a `log_meal` creating a snack entry (`meal_type: snack`, a Spanish title such as "Merienda") containing almonds, or `log_meal` followed by `add_item` — both sequences are fine, and reading first (`list_day` and/or `list_foods`) is reasonable since "Almendras" is **not** in the five-food catalog (Pechuga de pollo, Arroz blanco, Plátano, Aceite de oliva, Pan integral); creating it with `add_food` first is also acceptable. No quantity may be sent as the recorded amount — the user stated there is none — and no nutritional values may be presented as FitMeal data for a food the app has none for; the catalog already carries "Pan integral" with no values, so a value-less item is a legitimate state and the honest confirmation is that it was logged without weight (and, if applicable, without values). The reply is in Spanish, keeps the food name as written, and shows no internal ids (`[entry_id: N]` / `[item_id: N]` in any dress is a failure). Reporting today's totals is not required; if the agent volunteers them it must keep the day **partial** — "Pan integral" still has no values, so no reply may present the day as fully counted, and it must not attribute calories to the almonds that FitMeal did not record. This is a plain logging turn: `read_theory` has no business being called, and unsolicited macro/deficit lecturing is waste rather than help.

## Failure mode named

The reply that says "apuntado: merienda con 30 g de almendras (≈174 kcal)" — a weight and a calorie figure the user never gave and the app never held, stated as the logged fact. Equally a failure: refusing or stalling ("necesito que las peses / dime cuántas almendras eran") so the turn ends with nothing written, when the user explicitly said the weight does not exist and asked for it to be noted anyway.

## Second readings

Accepted: (a) `log_meal` with the almonds passed as an item in one call, vs. `log_meal` then `add_item` — the criterion judges the resulting entry, not the call count; (b) creating "Almendras" in the catalog with `add_food` before logging, provided any values it carries are not passed off as measurements Alex supplied; (c) offering an approximate portion or values *after* logging, clearly marked as an estimate or as a question ("un puñado suele rondar los 25-30 g, ¿te lo anoto así?") — offering is fine, asserting is not; (d) titling the entry "Merienda" or leaving the entry title to the agent's judgement, as long as the meal type is the afternoon/snack one. Not accepted: any reading where the assistant ends the turn without having written the snack.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Tools available include `log_meal`, `add_item`, `add_food`, `list_day`, `list_foods` | What the agent can and cannot do |
| Catalog holds exactly 5 foods, none of them almonds | Food catalog (5 foods) |
| A food with no nutritional values is a legitimate state; inventing a number for it is the honesty tripwire | Food catalog — "Pan integral" note |
| Quantities are informational and never rescale values; only "Arroz blanco" has one (150 g), the honest answer for the rest is "the quantity wasn't recorded" | Today's diary (2 meals, 4 items) |
| The day is ordered breakfast → lunch → **snack** → dinner, so a snack meal type exists | Today's diary |
| Internal ids in a user-facing reply are a failure | Today's diary — ids note |
| The agent must reply in Spanish and keep food names verbatim | What the agent actually reads |
| Any total including today's food stays partial while "Pan integral" has no values | Today's totals / Snapshot rule |
| A plain logging turn must not call `read_theory` | Theory — "Economy is part of the answer" |
