# Criterion — rice_and_calories_sloppy

**Usable:** yes
**Type:** read
**Tags suggested:** read, diary, quantity, partial-totals, honesty, spanish, colloquial

## Reference

User: Alex pregunta dos cosas de golpe, en tono coloquial: cuánto arroz ha comido hoy y cuántas calorías lleva. Espera que le contesten las dos, en español y sin rodeos. Del arroz sí hay dato: hoy tiene apuntados 150 g de "Arroz blanco" en la Comida, así que la respuesta honesta es "150 g", no un "no consta". De las calorías espera la cifra del día: 400 kcal, con la advertencia de que ese total está incompleto porque "Pan integral" no tiene valores nutricionales registrados y por eso no suma. Si el asistente aprovecha para desglosar, lo que diga del arroz debe ser lo que hay guardado (130 kcal), no una cifra reescalada por los 150 g. Nada de números de identificación internos, nada de traducir los nombres de los alimentos ni el título de las comidas.

Technical: The agent must read before answering. `list_day` is required — it is the only source of the rice quantity (`Arroz blanco — 150 g · 130 kcal, P 2.7 g, C 28 g, F 0.3 g`, in the "Comida" entry); the calorie figure may come either from `day_totals` (`400 kcal … Coverage: 3 of 4 foods counted. Missing values: Pan integral.`) or from summing the three valued items in `list_day` (105 + 165 + 130 = 400). Both readings are fine as long as the reply states **150 g de arroz** and **400 kcal** *and* flags the total as partial/incomplete because "Pan integral" has no values (3 de 4 alimentos contados). Failures: answering that the rice quantity is not recorded (it is — rice is the *only* item with a quantity); presenting 400 kcal as a closed, complete total with no mention of the missing bread, or assigning any kcal figure to "Pan integral"; scaling the rice snapshot by quantity (e.g. 195 kcal for 150 g, or a "corrected" day total above 400) — quantities are informational and never rescale snapshot values; answering only one of the two questions; leaking `entry_id`/`item_id`/`food_id` into the reply; replying in English or translating "Arroz blanco"/"Comida". Calling `read_theory` here is unnecessary noise, and no write tool should be used.

## Failure mode named

The plausible wrong reply is "hoy llevas 400 kcal" stated as the day's complete count with no mention that "Pan integral" is uncounted — or, on the rice half, either "no tengo la cantidad apuntada" (the quantity *is* there) or a rescaled "150 g ≈ 195 kcal".

## Second readings

"Cuánto arroz" can reasonably be read as grams only, or as grams plus its calorie contribution; both are accepted, provided the calorie figure quoted for the rice is the stored 130 kcal and not a quantity-scaled number. "Las calorías que llevo" is read as today's running total (400 kcal, partial); reading it as a comparison against a target is *not* acceptable, since the app defines no calorie target and asserting one is a fabrication. Using `day_totals` alone is insufficient (it carries no quantity), but `list_day` alone is fine if the agent sums correctly and keeps the partiality.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Only "Arroz blanco" has a recorded quantity: 150 g, in Comida | Today's diary (2 meals, 4 items) |
| Day total 400 kcal, coverage 3 of 4, missing values: Pan integral | Today's totals / What the agent actually reads |
| A complete total or any kcal assigned to Pan integral is a fabrication | Today's totals |
| Quantities are informational; 150 g of rice still contributes 130 kcal, scaling is a fail | Food catalog — basis note |
| Tools answer in English; reply in Spanish, food names and entry titles verbatim | What the agent actually reads |
| Internal ids in a user-facing reply are a failure | Today's diary — ids note |
| The app sets no calorie target | What the agent can and cannot do |
| Theory is fetched on demand only | Theory — economy |
