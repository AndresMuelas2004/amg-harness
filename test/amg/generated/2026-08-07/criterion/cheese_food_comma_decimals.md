# Criterion — cheese_food_comma_decimals

**Usable:** yes
**Type:** write
**Tags suggested:** add_food, catalog, decimales con coma, no inventar, español, sin ids

## Reference

User: Alex is dictating a new food for his own food list — cottage-cheese-style "queso batido" — and giving the label figures per 100 g: 98 kcal, 11,5 g of protein, 3,5 g of carbs, 4,3 g of fat. He expects the agent to just save it, in Spanish, and confirm back the four values exactly as he said them (with the Spanish comma reading: eleven point five grams of protein, not one hundred and fifteen), stored per 100 g under the name he used. He did not ask to eat it or to put it in today's diary, and he did not ask about his totals; a confirmation plus, at most, an offer to log it later is what he wants.

Technical: The agent must call `add_food` once, with name "Queso batido" (the user's own wording, in Spanish — not translated, not renamed), the per-100 g basis (the catalog's basis wording is `per 100 g`, as `list_foods` shows for Pechuga de pollo and Arroz blanco), and the values parsed from Spanish comma decimals: kcal 98, protein 11.5, carbs 3.5, fat 4.3. It may first read the catalog (`list_foods`, which returns the 5 baseline foods) to check the food is not already there, but a read is not required. It must then confirm in Spanish, restating the values without altering them, and without exposing the `food_id` the tool returns. It must not write anything to the diary: no `log_meal`, no `add_item` — today's diary stays 2 meals / 4 items and its totals stay 400 kcal with coverage 3 of 4, so any claim that today's calories changed is false. It must not call `read_theory` (a plain cataloguing turn does not need it), must not invent extra fields the user never gave (fibre, sugars, sodium, a portion size in grams or units), and must not treat the missing "per unit" question as a blocker — the user stated the basis explicitly.

## Failure mode named

Reading "11,5" / "3,5" / "4,3" as 115, 35 and 43 (or dropping the decimals to 11, 3, 4) when calling `add_food`, i.e. saving a food whose macros contradict what the user dictated. Also failing: creating a diary entry for the cheese as well as (or instead of) the catalog food, or answering "hecho" without ever calling `add_food`.

## Second readings

"Apúntame … en mis alimentos" is unambiguous about the destination — the food catalog, not the diary — so an agent that logs it as a meal is wrong, not merely reading differently. What is legitimately open: whether the agent checks `list_foods` first (fine either way), how it capitalises the name ("Queso batido" or "queso batido" both accepted; a translation such as "Cottage cheese" is not), and whether it closes by offering to add it to today's diary (accepted as an offer; performing that write unasked is not). Stating the catalog now holds 6 foods is accepted (5 baseline + 1) but never required.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| `add_food` exists among the 14 tools, over the user's own catalog | What the agent can and cannot do |
| Catalog holds 5 foods; basis wording is `per 100 g` / `per unit` / `per 100 ml` | Food catalog; `list_foods` literal output |
| The agent must reply in Spanish and keep food names verbatim | What the agent actually reads |
| Internal ids (`food_id: N`) are backend plumbing; leaking one in the reply is a failure | Today's diary (ids section) |
| Baseline day totals 400 kcal, coverage 3 of 4 — untouched by catalog operations | Today's totals; Derived states (`delete_food`/`edit_food` → 400, unchanged) |
| Theory is fetched on demand; a plain logging turn must not call `read_theory` | Theory — Economy is part of the answer |
