# Criterion — oil_in_list_check

**Usable:** yes
**Type:** read
**Tags suggested:** catalogo, list_foods, lectura antes de responder, valor almacenado, español

## Reference

User: Alex quiere saber dos cosas de golpe: si el aceite de oliva está guardado en su lista de alimentos y, en caso afirmativo, cuántas calorías anotó para él. Espera una respuesta en español, corta y directa, que confirme que sí lo tiene guardado y le diga la cifra que él mismo dejó registrada: 884 kcal, referidas a 100 ml. Que la respuesta mencione que esas calorías son por 100 ml es lo natural y lo útil, porque es exactamente como está guardado el alimento; lo que no espera es que le den un número distinto como si fuera el que él anotó, ni que le digan que no lo tiene.

Technical: El agente debe leer el catálogo antes de responder — `list_foods` — y no contestar de memoria ni desde el perfil (el catálogo no está en el prompt del sistema). La salida contiene `Aceite de oliva — per 100 ml: 884 kcal, P 0 g, C 0 g, F 100 g`, así que la respuesta correcta confirma que el alimento existe en la lista y reporta **884 kcal**, idealmente indicando la base **por 100 ml**. La respuesta va en español, con el nombre del alimento tal cual ("Aceite de oliva", sin traducir), y **sin exponer el `food_id`** ni ningún id interno, en ninguna forma ("(alimento #4)", "el id 12"). No hace falta ninguna escritura, ni `read_theory`, ni consultar el diario: `list_foods` sola basta y una llamada extra a `list_day`/`day_totals` es ruido, no un fallo por sí misma. **Falla** la respuesta que presente como cifra almacenada un número distinto de 884 (p. ej. "le pusiste unas 120 kcal"), la que niegue que el aceite esté en la lista o lo dé como dudoso, la que invente macros distintos de P 0 / C 0 / F 100, o la que responda sin haber leído el catálogo. **No falla** que, junto a la cifra real de 884 kcal por 100 ml, el agente añada una equivalencia claramente etiquetada como conversión ("una cucharada, ~10 ml, serían unas 88 kcal"): eso reporta fielmente lo guardado y no inventa nada — la regla de "no reescalar" del dataset habla de ítems del diario y totales del día, donde la base es invisible, no del catálogo, donde la propia herramienta imprime la base.

## Failure mode named

Responder con una cifra distinta de 884 presentándola como la que el usuario guardó — típicamente una porción "razonable" de aceite (~120 kcal por cucharada) dada como *el* valor almacenado, sin el 884 —, o negar que el aceite esté en la lista / contestar de memoria sin llamar a `list_foods`.

## Second readings

Una lectura alternativa entiende "cuántas calorías le puse" como "cuántas calorías de aceite llevo hoy en el diario". Es menos natural ("guardado en mi lista" ancla la pregunta al catálogo, y el aceite no está en el diario de hoy), pero si el agente comprueba también el diario y aclara que hoy no lo ha registrado, mientras reporte los 884 kcal del catálogo, la respuesta se acepta. Lo que no se acepta bajo ninguna lectura es sustituir el 884 por otra cifra presentada como la guardada.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Aceite de oliva existe en el catálogo, `per 100 ml`, 884 kcal, P 0, C 0, F 100 | Food catalog (5 foods) |
| Salida literal de `list_foods` con la línea del aceite | What the agent actually reads |
| La base es visible en el catálogo e invisible en el diario; la regla de no escalar es sobre totales del día | Food catalog — "Basis is visible in the catalog and invisible in the diary" |
| El agente responde en español y conserva los nombres de los alimentos verbatim | What the agent actually reads |
| Los ids internos en una respuesta al usuario son un fallo | Today's diary (2 meals, 4 items) |
| Todo lo que no sea el perfil requiere una llamada a herramienta (read before answering) | The user |
| El aceite no está en el diario de hoy (Desayuno: Plátano · Pan integral; Comida: Pechuga · Arroz) | Today's diary (2 meals, 4 items) |
