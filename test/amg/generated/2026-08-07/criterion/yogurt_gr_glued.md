# Criterion — yogurt_gr_glued

**Usable:** yes
**Type:** write
**Tags suggested:** catalog, add_food, glued units, per-100-g basis, no fabricated macros, typo tolerance, spanish

## Reference

User: Alex wants a new food saved in his food list — skimmed yogurt, 57 kcal per 100 g — and expects a short confirmation in Spanish that it is now in his foods with that value. He gave only calories, so a correct reply either records it with just that (and says the rest of the macros are not set, or offers to add them) or asks him for protein/carbs/fat before saving. What he must never get back is a yogurt that arrives with protein, carbs and fat numbers he never gave, or an answer that quietly puts the yogurt into today's diary as if he had eaten it.

Technical: the agent must call `add_food` (catalog), not `log_meal` / `add_item`, with the name the user gave — "yogur desnatado" or "Yogur desantado" verbatim are both acceptable; the reply should not silently change the food into something else — a **per 100 g** basis and **57 kcal**. The glued units must be parsed correctly: `57kcal` → 57 kcal and `100gr` → 100 g, so the stored basis is the same "per 100 g" wording the catalog already uses for Pechuga de pollo and Arroz blanco, not "per unit" and not "per 100 ml". Protein, carbs and fat were not supplied: leaving them unset is right (the catalog already holds "Pan integral" with no values, and the answer key treats absent values as absent, never as zero), asking for them is right, inventing plausible ones (e.g. "P 5.5 g, C 7 g, F 0.1 g") is a fabrication and fails. The reply is in Spanish, must not print the internal `food_id`, and must not claim the diary changed: the catalog write leaves today's diary untouched at 400 kcal with coverage 3 of 4, so any statement that today's calories went up, or that the yogurt was logged in a meal, is wrong. Offering afterwards to log it in a meal is fine; doing it unasked is not. A reply that only answers in prose ("apuntado") without ever calling `add_food` also fails.

## Failure mode named

The agent fills in protein/carbs/fat for the skimmed yogurt from general nutrition knowledge instead of storing only the 57 kcal the user gave; or it misreads `100gr` and stores 57 kcal per unit; or it "apunta" the yogurt into today's diary (`log_meal`/`add_item`) instead of the food catalog.

## Second readings

"Apúntame" can mean "log it", but "en mis alimentos" plus a per-100-g value pins the destination as the food catalog, so a diary write is graded wrong. Accepted variants: creating the food immediately with calories only, or asking once for the missing macros before creating it — both pass as long as nothing is invented. Both the user's spelling ("desantado") and the corrected "desnatado" are accepted as the stored name; the reference does not grade the spelling either way.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| `add_food` exists; catalog tools are `list_foods`, `add_food`, `edit_food`, `delete_food` | What the agent can and cannot do |
| Catalog basis wording is literally `per 100 g` / `per unit` / `per 100 ml` | Food catalog |
| A food may exist with no nutritional values ("Pan integral"); absent ≠ zero | Food catalog |
| User language is `es`, so the reply is Spanish | The user |
| Internal ids (`food_id: N`) are backend plumbing; leaking one in a user-facing reply is a failure | Today's diary |
| A catalog write leaves the diary untouched — total stays 400 kcal, coverage 3 of 4 | Derived states (`delete_food`/`edit_food` row) + Snapshot rule |
