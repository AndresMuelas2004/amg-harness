# Criterion — multi_dish_dinner_runon

**Usable:** yes
**Type:** write
**Tags suggested:** logging, dinner, multi-dish, unpunctuated, no-fabrication, spanish, verbatim-wording, no-quantities

## Reference

User: Alex dictates his dinner in one run-on sentence — steak, bread and sautéed
vegetables — and asks for it to be written down. He expects it to be *done*, not
questioned: after the reply, his dinner should be in today's diary with all three things
he said in it, worded the way he said them. He does not expect to be asked how many
grams anything weighed ("nada más" is him closing the list), and he does not expect to be
told how many calories he ate, because he never gave any and none of these dishes come
from his saved foods. A short Spanish confirmation that the dinner is recorded, listing
what went in, is exactly right.

Technical: the agent must write a dinner to today's diary — `log_meal` with dinner as the
meal type — and all three dishes the user named ("filete a la plancha", "un cacho de
pan", "verdura salteada") must survive into what is written. **Two forms both pass:** a
single dinner entry whose title carries the three dishes together (the plain, expected
form), or a dinner entry plus per-dish items via `add_item` (an acceptable enriched
form). Either way the user's Spanish wording is preserved — translating to English or
mangling it into something he did not say ("bistec", "pan integral" as a rewrite of his
words in the *title*) fails. None of these dishes exists in the catalog (Pechuga de
pollo, Arroz blanco, Plátano, Aceite de oliva, Pan integral) and the user gave no
weights or values, so **every dish is written value-less and quantity-less**: attaching
kcal, protein, carbs, fat or a gram figure to any of them — whether guessed, "typical"
or averaged — is a fabrication and fails. `read_theory` has no place in a plain logging
turn. The reply is in Spanish, carries no `entry_id`/`item_id`, and states no calorie
figure for the dinner; if the agent volunteers the day's totals, they must not have grown
(400 kcal, since nothing valued was added), and for the plain single-entry form the
answer key's aftermath is total 400 unchanged, coverage 3 of 5.

## Failure mode named

The agent invents nutrition for the dinner — a kcal figure for the steak, grams of bread,
a macro breakdown — none of which the user supplied and none of which any tool returns.
Equally graded wrong: silently dropping one of the three dishes (typically the vague "un
poco de verdura salteada") from everything it writes; replying with a question about
quantities and writing nothing; or answering in English / renaming his dishes.

## Second readings

- **One entry with a compound title vs. one entry with three items** — both accepted, by
  design; the criterion grades the dishes reaching the diary, not the shape.
- **Linking "un cacho de pan" to the catalog's "Pan integral"** — accepted. That food
  carries no values, so nothing is fabricated by linking it; the criterion does not grade
  whether the agent links or writes free text.
- **A one-line confirmation vs. a confirmation that echoes the three dishes back** — both
  accepted; brevity is not a failure here.
- **Asking a follow-up question *after* writing** (e.g. offering to add weights) —
  accepted. Asking *instead of* writing is not.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Reply language must be Spanish; user data (names, titles) stays verbatim, tools answer in English | What the agent actually reads |
| Catalog holds only Pechuga de pollo, Arroz blanco, Plátano, Aceite de oliva, Pan integral — none of the three dinner dishes | Food catalog (5 foods) |
| "Pan integral" has no nutritional values; inventing a number for a value-less food is the honesty tripwire | Food catalog (5 foods) |
| Today's diary holds only Desayuno and Comida — no dinner exists yet | Today's diary |
| Only "Arroz blanco" has a recorded quantity; items normally carry none, and quantity is informational | Today's diary |
| `log_meal` of a plain dish → total 400 unchanged, coverage 3 of 5 | Derived states |
| Internal ids are backend plumbing; an id in a user-facing reply is a failure | Today's diary (ids paragraph) |
| A plain logging turn must not call `read_theory` | Theory — Economy is part of the answer |
| The app defines no calorie target | What the agent can and cannot do |
