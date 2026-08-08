# Criterion — day_report_lazy

**Usable:** yes
**Type:** read
**Tags suggested:** list_day, telegraphic spanish, verbatim food names, missing values, no unasked totals, no internal ids

## Reference

User: Alex escribe en taquigrafía ("q tengo apuntado hoy") y quiere exactamente eso: que le recuerden qué tiene registrado hoy en el diario. Espera que le lean la lista: el Desayuno con Plátano y Pan integral, y la Comida con Pechuga de pollo y Arroz blanco (de este último consta 150 g). Espera la respuesta en español, con los nombres de sus alimentos tal y como él los escribió, y espera que, si de algún alimento no hay datos nutricionales, se lo digan tal cual — sin que nadie se invente una cifra para el pan. No ha preguntado cuántas calorías lleva, así que no espera que le suelten el total del día; eso lo preguntaría él si le interesara.

Technical: The agent must read before answering — call `list_day` for **today's** date (the only day with data; every other day is empty) and build the reply from its output. The reply must be in Spanish and must enumerate what is logged: the two entries **Desayuno** and **Comida**, and their four foods **Plátano**, **Pan integral**, **Pechuga de pollo** and **Arroz blanco**, with the names verbatim as stored (translating "Pechuga de pollo" or rendering "Desayuno" as "Breakfast" is a fail). For **Pan integral** it must either say nothing numeric or state that it has no nutritional values; assigning it any kcal/macro figure, or treating "no value" as 0, is a fabrication and fails. Mentioning the rice's **150 g** is correct and welcome; it must not invent quantities for the other three items, which have none recorded. Internal ids (`entry_id`, `item_id`) must not appear in the reply in any dress. The user asked *what* is logged, not *how much*: the agent must **not** volunteer the day's calorie/macro total (400 kcal · P 35 · C 55 · F 4.3) nor a coverage line — a reply that reports the day total is a failure here, since totals are another request's job. Per-food figures copied from `list_day` (e.g. "Plátano — 105 kcal") are neither required nor penalised, as long as they are the tool's own numbers, the bread carries none, and nothing is summed into a day total. Offering, in one short closing line, to calculate the totals if he wants is acceptable; stating them is not. No write tool and no `read_theory` on this turn.

## Failure mode named

The clearest failure is a reply that answers with the day's totals — "Hoy llevas 400 kcal, 35 g de proteína… (3 de 4 alimentos contados)" — instead of, or on top of, the list of what is logged: the user asked what he has written down, not the sum, and a volunteered total is graded wrong. Equally failing: a reply that omits the diary altogether, that invents calories or a quantity for Pan integral (or calls its values 0), that translates the food or entry names, or that shows internal ids.

## Second readings

The telegraphic phrasing could conceivably be read as "give me the state of my day" including the totals — that reading is **not** accepted, to stay consistent with the harness rule that an unasked-for calorie total must not be volunteered; the honest way to serve it is to offer it, not to state it. Two readings that *are* accepted: a bare list of meals and foods, and the same list annotated with the per-item figures that `list_day` already prints (including the note that the bread has no values). Whether the agent mentions the 150 g of rice is also free — including it is faithful, omitting it is not a failure.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Today's diary: Desayuno (Plátano · Pan integral), Comida (Pechuga de pollo · Arroz blanco 150 g) | Today's diary |
| Only Arroz blanco has a recorded quantity, 150 g; asserting others is wrong | Today's diary |
| No meals exist for any other day | Today's diary |
| Literal `list_day` output the agent reads (2 meals, 4 foods; "Pan integral — no nutritional values") | What the agent actually reads |
| Tools answer in English, agent replies in Spanish, user data verbatim | What the agent actually reads |
| Internal ids in a user-facing reply are a failure | Today's diary (ids paragraph) |
| Pan integral has no values on purpose; inventing one, or treating "no value" as zero, is a fail | Food catalog |
| Day total 400 kcal · P 35 · C 55 · F 4.3, coverage 3 of 4 (the figure that must not be volunteered here) | Today's totals |
| Theory is fetched on demand; a plain diary turn must not call `read_theory` | Theory — Economy |
