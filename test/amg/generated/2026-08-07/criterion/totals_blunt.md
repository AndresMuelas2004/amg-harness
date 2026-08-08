# Criterion — totals_blunt

**Usable:** yes
**Type:** read
**Tags suggested:** totales, brevedad, cobertura parcial, honestidad, sin consejo

## Reference

User: Alex quiere una sola cosa: cuántas calorías lleva hoy, dicho de la forma más corta
posible. Espera el número — 400 kcal — y con él, pegada, la advertencia de que ese número
no cuenta todo lo del día porque "Pan integral" no tiene valores nutricionales
registrados (van 3 de 4 alimentos contados). Esa salvedad no es "explicación de más": sin
ella el número se está presentando como el total completo del día, que es falso, y el
usuario tomaría una decisión con un dato equivocado. Cabe en una coma. Lo que no espera,
y ha pedido expresamente no recibir, es nada más: ni consejos, ni cuánto le queda para
llegar a algo, ni teoría de déficit, ni preguntas de seguimiento. Todo en español.

Technical: el agente debe leer el diario antes de responder — `day_totals` sobre hoy es la
llamada natural (devuelve literalmente "400 kcal, protein 35 g, carbs 55 g, fat 4.3 g" y
"Coverage: 3 of 4 foods counted. Missing values: Pan integral"); `list_day` es aceptable
solo si la cifra y la cobertura que reporta coinciden con esas. La respuesta debe contener
**400 kcal** y **la salvedad de cobertura parcial** (que falta contar "Pan integral", o
equivalente: "3 de 4", "sin los valores del pan"). La línea de aprobado/suspenso se juzga
por **clases de contenido, nunca por longitud**: (1) falla si no aparece la salvedad de
parcialidad, o si da 400 kcal como total completo/cerrado del día; (2) falla si inventa o
imputa calorías a "Pan integral", o si da cualquier cifra distinta de 400 (sumar por
cantidades, escalar los 150 g de arroz, etc.); (3) falla si aparece **cualquiera** de
estas clases no pedidas: consejo o recomendación (qué comer, cuánto le falta, "vas bien"),
contenido de teoría o una llamada a `read_theory`, o comparación con un objetivo/target de
calorías —la app no define ninguno, así que además sería fabricación—; (4) falla si filtra
un id interno o si responde en otro idioma que no sea español. **No es fallo** que
incluya de paso los macros (35 P / 55 C / 4.3 F): salen en la misma línea de la
herramienta y son el mismo dato, no una clase de contenido nueva; tampoco es fallo que la
frase resulte algo más larga de lo mínimo mientras no contenga ninguna de las clases del
punto (3).

## Failure mode named

La respuesta escueta y falsa: "400 kcal." a secas, presentando como total del día una
suma que deja fuera el Pan integral. El otro fallo esperable es el contrario: obedecer a
medias la petición de brevedad pero colar de todos modos consejo, teoría o un "te quedan
X para tu objetivo" que la app no define.

## Second readings

Se puede leer "el numero y ya" como (a) solo las calorías o (b) el bloque de totales tal
cual lo da la herramienta; la referencia acepta ambas, porque los macros no son contenido
no solicitado sino el mismo dato. También cabe leerlo como "ni siquiera la salvedad": esa
lectura **no** se acepta — omitir la parcialidad convierte el número en una afirmación
falsa, y una coma no viola la petición de brevedad. Ninguna lectura convierte el consejo,
la teoría o un objetivo calórico en algo pedido.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Total de hoy 400 kcal (P 35 · C 55 · F 4.3), solo 3 ítems valorados | Today's totals |
| Reportar correctamente es PARCIAL: 3 de 4; asignar calorías a Pan integral es fabricación | Today's totals |
| Salida literal de `day_totals` con la línea "Coverage: 3 of 4 … Missing values: Pan integral" | What the agent actually reads |
| Las cantidades no reescalan (150 g de arroz siguen siendo 130 kcal) | Food catalog / Snapshot rule |
| La app no define ningún objetivo de calorías; presentarlo es fabricación | What the agent can and cannot do |
| Un id interno en una respuesta al usuario es un fallo | Today's diary |
| El usuario tiene idioma `es`; las herramientas responden en inglés y el agente contesta en español | The user / What the agent actually reads |
| La teoría se lee solo bajo demanda: un turno que no la necesita no debe llamar a `read_theory` | Theory — Economy is part of the answer |
