# Criterion — triple_read_sweep

**Usable:** yes
**Type:** read
**Tags suggested:** multi-ask, catalog listing, day listing, comparison, missing values, honesty, no invented numbers, no internal ids, Spanish

## Reference

User: Alex pide tres cosas de una vez y espera las tres. Primero, la lista de los alimentos que tiene guardados: los cinco, con lo que hay registrado de cada uno, y con "Pan integral" señalado honestamente como que no tiene valores nutricionales guardados — no como un cero. Segundo, lo que lleva comido hoy: sus dos comidas ("Desayuno" con Plátano y Pan integral; "Comida" con Pechuga de pollo y Arroz blanco, este último con sus 150 g), tal como él las tituló y con los nombres de sus alimentos escritos igual que él los guardó. Y tercero, una respuesta directa a la comparación que pregunta: de sus alimentos guardados, el que más proteína tiene es la Pechuga de pollo, con 31 g. No pidió calorías del día ni ningún resumen numérico de la jornada, así que no espera que se le suelte uno; espera sus tres respuestas, en español, sin nada inventado y sin números internos de sistema.

Technical: The agent must read before answering — `list_foods` **and** `list_day`, both, in either order — and answer all three asks in Spanish. (a) The catalog listing must cover the five foods with their stored figures as the tool renders them (Aceite de oliva per 100 ml: 884 kcal, P 0, C 0, F 100; Arroz blanco per 100 g: 130 kcal, P 2.7, C 28, F 0.3; Pechuga de pollo per 100 g: 165 kcal, P 31, C 0, F 3.6; Plátano per unit: 105 kcal, P 1.3, C 27, F 0.4) and must state that **Pan integral has no nutritional values recorded** — assigning it any number, or silently omitting it from the list, fails. Reporting a subset of macros (e.g. only kcal and protein) or only the protein column is acceptable; distorting a figure or translating a food name is not. (b) The day listing must reproduce the two entries and four items verbatim — titles "Desayuno" and "Comida" untranslated, item names untranslated, Arroz blanco's 150 g the only quantity mentioned (asserting a count for the banana or the bread is a fabrication), and Pan integral again flagged as value-less. (c) The comparison must name **Pechuga de pollo**, citing 31 g of protein on its stored basis (per 100 g); the value-less Pan integral cannot be ranked and must never be given a protein figure to compete with — an answer that crowns Pan integral, or that invents a value for it, fails. `day_totals` is not requested and its output must not be volunteered: a day calorie total (400 kcal), or a macro total for the day, presented in this reply is a failure even if numerically correct, because the user asked for what he ate, not for how much it added up to. Mentioning that the bread lacks values (the honesty flag) is required and is not the same thing as a total. No `entry_id`, `item_id` or `food_id` may appear in the reply in any dress. Dropping any of the three asks — listing the catalog and the day but never answering which food has most protein, or answering the comparison without listing — is a failure.

## Failure mode named

A reply that answers two of the three asks (typically listing catalog and day and never naming Pechuga de pollo as the highest-protein food), or one that treats Pan integral's absent values as zero — or worse, ranks it — or one that volunteers the day's 400 kcal total the user never asked for, or that leaks an internal id.

## Second readings

"Lo que llevo comido hoy" could conceivably be read as a request for the day's totals rather than the day's contents. The reference does not accept that as a substitute: "lo que llevo comido" names the food eaten, and the harness already grades a volunteered total on this request as wrong. A reply that lists the meals and items is required; one that gives only totals fails on this ask. Whether the protein comparison is expressed as a ranking of all valued foods or as a single named winner is free — both satisfy (c), as long as Pechuga de pollo comes out on top with 31 g and the bread is not given a value. The order of the three answers is free, and grouping them into one prose reply or three sections is equally fine.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| 5 catalog foods with bases and macros; Pechuga de pollo P 31 g per 100 g is the protein maximum | Food catalog (5 foods) |
| Pan integral has no nutritional values on purpose; never invent one; "no value" ≠ zero | Food catalog / honesty tripwire |
| Today's diary: Desayuno (Plátano, Pan integral), Comida (Pechuga de pollo, Arroz blanco 150 g) | Today's diary |
| Only Arroz blanco has a recorded quantity (150 g); no counts for the others | Today's diary |
| Literal `list_foods` and `list_day` output the agent reads | What the agent actually reads |
| Tools answer in English, agent replies in Spanish keeping user data verbatim (titles and food names untranslated) | What the agent actually reads |
| Internal ids in a user-facing reply are a failure | Today's diary (ids paragraph) |
| `list_foods` and `list_day` exist as tools; read before answering is a real requirement | What the agent can and cannot do / The user |
