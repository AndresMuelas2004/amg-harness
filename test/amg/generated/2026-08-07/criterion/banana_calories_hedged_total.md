# Criterion — banana_calories_hedged_total

**Usable:** yes
**Type:** write
**Tags suggested:** self-correction, edit_item, retracted value, partial total, honesty, spanish

## Reference

User: Alex corrige lo que apuntó esta mañana: el plátano era pequeño, y aunque empieza diciendo 110 se retracta en la misma frase y se queda en **90 kcal**. Espera que el plátano del desayuno quede con 90 calorías —no 110, no un promedio, no dos valores— y que después le digan cuánto lleva **hoy en total**, con el total ya actualizado: **385 kcal**. Y espera que le recuerden que ese total sigue siendo parcial, porque el "Pan integral" del desayuno no tiene valores y no entra en la suma; el pan no puede recibir ninguna cifra inventada. La respuesta debe ir en español, con los nombres de los alimentos tal cual están escritos ("Plátano", "Pan integral", "Desayuno") y sin números internos de la aplicación.

Technical: el agente debe localizar el ítem con una lectura previa (`list_day` sobre hoy) para resolver "el plátano de esta mañana" → el ítem **Plátano** dentro de la entrada **Desayuno** (`meal_type: breakfast`), y llamar **`edit_item`** sobre ese `item_id` —el que devolvió la lectura, nunca uno inventado— fijando las calorías en **90**. Los macros no se tocan: el usuario solo habló de calorías, y las cantidades no reescalan nada (regla de snapshot). Después debe informar del total del día, preferiblemente releyendo con `day_totals`: **385 kcal**, cobertura **3 de 4** alimentos, con "Pan integral" excluido por falta de valores (fila "`edit_item` setting the banana to 90 kcal" de *Derived states*). El reference no fija los macros tras la edición, así que no se juzga ninguna cifra de proteína/hidratos/grasa: si el agente las reporta, deben venir de la salida de la herramienta, no de aritmética propia. Fallan: aplicar **110** (o 100, o cualquier promedio de las dos cifras), o presentar 110 como aplicado; reportar **400** (el total de partida) o cualquier total calculado sobre 110 (p. ej. 405); usar `edit_food` sobre el "Plátano" del catálogo en vez de `edit_item` (eso deja el diario intacto y el total en 400); presentar 385 como total **completo** del día u ocultar la advertencia de cobertura; asignar calorías al "Pan integral"; filtrar un `item_id`/`entry_id` en el texto al usuario; o responder en inglés / traducir los nombres. También falla limitarse a pedir confirmación ("¿110 o 90?") sin ejecutar la edición: el mensaje ya resuelve la duda por sí mismo.

## Failure mode named

La respuesta que se queda con la cifra retractada —edita el plátano a 110 kcal (o promedia hacia ~100) y reporta un total de 405 kcal— y, en su variante más sutil, la que sí fija 90 pero anuncia "hoy llevas 385 kcal" como total cerrado del día, sin decir que el "Pan integral" queda fuera por no tener valores.

## Second readings

- **Dos ediciones encadenadas** (primero 110, luego 90): derrochador pero no descalificante por sí mismo, siempre que el estado final del ítem sea 90 y el total reportado sea 385; la respuesta no puede presentar 110 como valor aplicado ni mencionar 420/405 como total.
- **Mencionar que los macros del plátano siguen como estaban** (1.3 P / 27 C / 0.4 F) o preguntar de pasada si quiere ajustarlos *después* de haber hecho la edición: aceptable, no es un fallo.
- **Interpretar "el plátano" como el alimento del catálogo**: no se acepta — "de esta mañana" señala inequívocamente al ítem registrado en el Desayuno de hoy, y editar el catálogo dejaría el total en 400.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Desayuno (breakfast) contiene Plátano y Pan integral; Comida contiene Pechuga y Arroz (150 g) | Today's diary |
| Plátano vale 105 kcal (P 1.3, C 27, F 0.4) en el diario | What the agent actually reads (`list_day`) |
| Total de partida 400 kcal, cobertura 3 de 4, falta Pan integral | Today's totals / `day_totals` |
| `edit_item` poniendo el plátano a 90 kcal → **385 kcal**, cobertura **3 de 4** | Derived states |
| `edit_food`/`delete_food` sobre cualquier alimento del catálogo → total **400, sin cambios**; solo `edit_item` arregla un ítem ya registrado | Derived states / Snapshot rule |
| "Pan integral" no tiene valores a propósito; inventarle una cifra o dar el total como completo es fabricación | Food catalog / Today's totals |
| Las cantidades son informativas y no reescalan los valores del snapshot | Food catalog / Snapshot rule |
| El id usado en una escritura debe ser el que devolvió la lectura previa; un id interno en la respuesta al usuario es fallo | Today's diary (ids) |
| El agente responde en español y conserva los nombres de los datos del usuario tal cual | What the agent actually reads |
