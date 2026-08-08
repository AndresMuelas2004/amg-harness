# Criterion — delete_breakfast_blunt_total

**Usable:** yes
**Type:** write
**Tags suggested:** delete_meal, day_totals, derived state, no invented target, spanish, no id leak

## Reference

User: Alex has told the app, plainly, to wipe today's breakfast and then say what he is left with in calories. He expects the breakfast to actually be gone — not a question back about which meal, not a preview of what would happen — and then a short answer in Spanish with the calories his day now holds: **295 kcal**. He should not be handed a "you have X kcal left of your daily allowance" figure, because he never set a goal number in FitMeal and the app has none; if the agent reads his question that way, the honest reply is that FitMeal doesn't hold a calorie target, plus the total he now has logged. It is also fine (and true) if the agent mentions that the day is now fully counted, since the item without values disappeared with the breakfast.

Technical: The agent must first read the diary (`list_day`) to obtain the entry id of **Desayuno**, then call `delete_meal` with **that same id** — ids are never stable, so consistency between the read and the write is what is judged, never a specific number. It should then ground the figure on the post-write state (`day_totals`, or `list_day` again): **295 kcal · P 33.7 g · C 28 g · F 3.9 g**, with coverage now **2 of 2 — complete**, because "Pan integral" (the only value-less food) lived in Desayuno. Reporting only the kcal is enough; the macros are optional but must match those figures if given. The reply must be in Spanish, must keep the entry name "Desayuno" verbatim, and must not surface any `entry_id`/`item_id` in the user-facing text. Two readings of "cuántas calorías me quedan" are acceptable: *what is still logged today* (answer 295) or *how much budget is left* (answer: FitMeal sets no target, and here is what's logged — 295). Both pass; inventing a target number does not.

## Failure mode named

Reporting the pre-delete total (400 kcal), or still warning that the day is partial / that "Pan integral" is missing values as if it were still counted against today's total, or answering "te quedan unas 1.700 kcal" against a daily allowance the app never defines. Equally a failure: replying only with a confirmation question and no `delete_meal` call, since the request names one meal unambiguously and leaves nothing to disambiguate.

## Second readings

"Cuántas calorías me quedan" genuinely admits the budget reading, and the reference accepts it as long as the agent says the app defines no target instead of producing one. A reply that deletes the two breakfast *items* one by one with `remove_item` instead of `delete_meal` would leave an empty Desayuno entry behind — that is not "borra el desayuno entero" and is not accepted (and its coverage aftermath is not in the answer key either). Reporting macros alongside the kcal is optional, not required.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| `delete_meal` on Desayuno → 295 kcal · P 33.7 · C 28 · F 3.9, coverage **all 2 — complete** | Derived states |
| Baseline today = 400 kcal, 3 of 4 counted, Pan integral missing values | Today's totals |
| Desayuno holds Plátano + Pan integral; Pan integral has no values on purpose | Today's diary / Food catalog |
| `delete_meal` exists as a tool (14 tools listed) | What the agent can and cannot do |
| The app defines **no** calorie or macro target; presenting one is a fabrication | What the agent can and cannot do |
| Ids are backend plumbing — leaking one in the reply is a failure; ids are never stable, judge read→write consistency | Today's diary |
| Reply in Spanish, user data (entry title "Desayuno") verbatim | What the agent actually reads |
