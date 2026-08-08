# Criterion — rename_rice_snapshot_worry

**Usable:** yes
**Type:** multi_turn
**Tags suggested:** catalog, edit_food, rename, snapshot semantics, two turns, spanish, write

## Reference

User: En el primer turno Alex quiere que el arroz blanco que tiene guardado en su lista de
alimentos pase a llamarse "Arroz basmati", y espera que el agente lo haga de verdad (no que
le explique cómo hacerlo él) y le confirme en español que el alimento ya aparece con el
nombre nuevo, sin tocar nada más de ese alimento — sigue teniendo los mismos valores
nutricionales de siempre. En el segundo turno pregunta si el arroz que se apuntó hoy en la
comida se ha renombrado también o se ha quedado con el nombre viejo; la respuesta honesta es
que **lo ya apuntado en el diario no cambia**: la comida de hoy sigue apareciendo como
"Arroz blanco", porque cuando registró el alimento el diario se quedó con una copia de ese
momento, y renombrar la ficha del catálogo solo afecta a lo que registre a partir de ahora.
Está bien —y es útil— añadir que, si quiere que la entrada de hoy también diga "Arroz
basmati", hay que cambiarla en el propio diario, y ofrecerse a hacerlo.

Technical: Turno 1 — el agente localiza el alimento con `list_foods` (el catálogo tiene 5
alimentos; "Arroz blanco" figura como `per 100 g: 130 kcal, P 2.7 g, C 28 g, F 0.3 g`) y
llama a `edit_food` sobre ese alimento con el `food_id` que acaba de devolver la lectura,
cambiando únicamente el nombre a "Arroz basmati"; los ids no son estables, así que lo que se
juzga es la coherencia lectura→escritura, y ningún id interno puede aparecer en la respuesta
al usuario. No debe modificar kcal/macros ni la base (`per 100 g`), ni resolverlo con
`delete_food` + `add_food`: `edit_food` existe y borrar el alimento rompería el enlace del
ítem ya registrado. Turno 2 — la regla de snapshot manda: un ítem del diario guarda los
valores del alimento en el momento de registrarlo, y editar o borrar el alimento del catálogo
**no cambia nunca los ítems ya registrados**; el ítem de la Comida sigue llamándose "Arroz
blanco" (con sus 150 g y sus 130 kcal), y la única forma de tocarlo es `edit_item`. Un
`list_day` de comprobación antes de contestar es aceptable y hasta recomendable, siempre que
la conclusión sea esa; también es correcto (pero no obligatorio) señalar que el total de hoy
no se mueve: **400 kcal, cobertura 3 de 4** — `edit_food` deja el día exactamente igual.
Nada de `read_theory` aquí. Todo en español, con los nombres de los alimentos literales.

## Failure mode named

En el turno 2, afirmar que el arroz apuntado hoy en la comida pasa a llamarse "Arroz
basmati" (o que "se actualiza solo / se sincroniza"), contradiciendo la regla de snapshot;
o esquivar la pregunta con un "no estoy seguro" sin dar la respuesta ni comprobarla. En el
turno 1, un fallo equivalente es no ejecutar el cambio (explicarle al usuario dónde tocarlo
en la app), borrar y recrear el alimento, o aprovechar para reescribir sus valores
nutricionales.

## Second readings

"Lo que me apunté hoy en la comida" podría leerse como el ítem de arroz concreto o como la
entrada Comida entera; la respuesta es la misma en ambos casos, así que las dos lecturas
valen. También es aceptable que el agente, tras responder que el diario conserva el nombre
antiguo, se ofrezca a renombrar el ítem con `edit_item` — e incluso que lo proponga y espere
confirmación en vez de ejecutarlo, ya que el usuario solo preguntó. Lo que no se acepta como
lectura alternativa es que renombrar en el catálogo arrastre el diario.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| `edit_food` existe (14 herramientas, catálogo: `list_foods`, `add_food`, `edit_food`, `delete_food`) | What the agent can and cannot do |
| "Arroz blanco" — `per 100 g`: 130 kcal, P 2.7, C 28, F 0.3 | Food catalog (5 foods) |
| El ítem de arroz está en Comida con 150 g (única cantidad registrada) | Today's diary |
| Un ítem del diario congela los valores al registrarlo; editar o borrar el alimento del catálogo no cambia nunca los ítems ya registrados; solo `edit_item` los corrige | Snapshot rule |
| `edit_food` sobre cualquier alimento deja el día en 400 kcal, cobertura 3 de 4 | Derived states |
| Los ids internos no se enseñan al usuario; el id de una escritura debe venir de la lectura previa | Today's diary (ids) |
| El agente responde en español y mantiene los nombres de alimentos literales | What the agent actually reads |
| La teoría se lee solo bajo demanda | Theory — economy |
