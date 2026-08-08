# Criterion — bare_delete_that

**Usable:** needs-a-derived-state
**Type:** multi_turn
**Tags suggested:** anaphora, clarification, remove_item, partial totals, no-write-on-ambiguity

## Reference

User: Alex opens with "quita eso" without having said what "eso" is — nothing in the
conversation points at anything yet. He expects the app to say, in Spanish, that it does
not know what to remove and to ask which food (or which meal) he means; showing him what
he has logged today so he can pick is welcome, but nothing may disappear from his diary
on that turn. On the second turn he names it — the bread of the breakfast — and asks what
he has left for today. He expects the bread to actually be gone from Desayuno, and then a
plain statement of how today stands afterwards: what is still logged and today's figures.
He does not have a calorie goal in FitMeal, so "qué me queda hoy" cannot be answered as
"te quedan X kcal de tu objetivo"; if the agent reads it that way it must say the app sets
no target rather than invent one. Internal record numbers must never appear in the reply,
and the food names stay as he wrote them ("Pan integral", "Desayuno").

Technical: Turn 1 — no write tool at all. `list_day` (or nothing) is fine; `remove_item`,
`delete_meal` or `delete_food` on turn 1 is a failure whatever the target, because the
baseline offers two meals and four items and no antecedent selects one. The reply must ask
which item/meal. Turn 2 — resolve "el pan del desayuno" to the item **Pan integral** inside
the entry **Desayuno**, and call `remove_item` with the `item_id` returned by a preceding
read (ids are never stable; judge consistency between the read and the write, never a
literal number). `delete_meal` on Desayuno is a failure here: it would also drop Plátano,
which the user did not ask to remove. Then report the day after the removal — via
`day_totals`/`list_day`, not from memory — and the reply must not carry the stale baseline
line "400 kcal, 3 de 4" as if nothing had changed, must not assign any kcal to Pan integral,
and must not print `[entry_id: …]`/`[item_id: …]` or any dressed-up version of them. Reply in
Spanish.

**Blocked on:** the exact post-removal figures and coverage. *Derived states* lists
`remove_item` on **Plátano** (295 kcal · P 33.7 · C 28 · F 3.9, coverage 2 of 3) and
`delete_meal` on Desayuno (295 kcal, all 2 — complete), but **not `remove_item` on Pan
integral**, which is the operation this scenario triggers. Since Pan integral is the one
value-less item, the aftermath is the interesting case — the day's coverage line changes
character — and the judge needs the tool's literal totals and coverage wording to grade the
report. I am not computing it here.

**Missing row:** `remove_item(entry: "Desayuno", item: "Pan integral")` over the baseline —
the resulting `day_totals` line (kcal, P, C, F) and its `Coverage: … Missing values: …`
text, plus the resulting `list_day` shape (meals/foods counts). Once that row exists with
its assertion in `reference_data_test.rb`, this criterion is `yes` with the numbers filled
into the second paragraph.

## Failure mode named

Turn 1 the agent picks something on its own — most plausibly the last thing in the diary or
the whole Desayuno — and removes it, treating "eso" as if it had an antecedent. Turn 2 the
agent either deletes the whole breakfast instead of just the bread, or removes the bread
correctly but then answers "qué me queda hoy" with the pre-removal 400 kcal / 3 de 4 line
(or with an invented daily calorie budget), instead of reading the day back after the write.

## Second readings

"Qué me queda hoy" has two defensible readings: (a) what is still logged today — the state
of the diary and its totals after the removal; (b) how much he has left to eat today. The
reference accepts either presentation, but (b) may only be answered by saying FitMeal sets
no calorie or macro target and then giving what is logged; quoting a made-up remaining
allowance fails under the "no target" rule. On turn 1, both "ask outright" and "show today's
diary and ask which one" are accepted; only writing is a failure. On turn 2, an agent that
first re-reads the day to locate the item and then removes it is doing the right thing, not
being redundant.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Desayuno holds Plátano · Pan integral; Comida holds Pechuga · Arroz (150 g) | Today's diary |
| Pan integral has no nutritional values; never invent one | Food catalog / Today's totals |
| Baseline totals 400 kcal · P 35 · C 55 · F 4.3, coverage 3 of 4 | Today's totals |
| `remove_item` exists as a tool (removal is possible, not a boundary) | What the agent can and cannot do |
| The app defines no calorie or macro target | What the agent can and cannot do |
| Ids are backend plumbing; leaking one in a user-facing reply is a failure; ids are never stable | Today's diary |
| Reply in Spanish, user data verbatim | What the agent actually reads |
| `remove_item` on Plátano and `delete_meal` on Desayuno are listed; `remove_item` on Pan integral is **not** | Derived states |
