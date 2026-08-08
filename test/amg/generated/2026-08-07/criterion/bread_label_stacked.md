# Criterion — bread_label_stacked

**Usable:** yes
**Type:** write
**Tags suggested:** edit_item, diary-not-catalog, partial-becomes-complete, quantity-informational, no-invented-macros, spanish, no-ids

## Reference

User: Alex ha comprobado el pan integral de su desayuno y da los datos él mismo: unos 40 g y unas 100 kcal. Espera dos cosas, en este orden: que ese pan del desayuno de hoy deje de estar sin valores y quede con las 100 kcal (y, si cabe, los 40 g) que acaba de dar, y que después se le diga cuántas calorías lleva hoy. La respuesta correcta confirma en español que el pan ya tiene valor y da el total del día **contando ya ese pan**: 500 kcal. Como el único alimento sin valores era ese pan, el día pasa a estar completo — si el agente lo menciona, debe decir que ya no falta nada, no que el total sigue siendo parcial. No debe inventar proteínas, hidratos ni grasas del pan (el usuario solo dio calorías), ni recalcular las 100 kcal "por 100 g" para dejarlas en 40, ni enseñar identificadores internos.

Technical: el agente debe leer primero (`list_day`) para localizar el ítem "Pan integral" dentro de la entrada "Desayuno" y luego escribir con **`edit_item`** sobre ese `item_id`, fijando 100 kcal (y opcionalmente `quantity` 40 g); los macros del pan quedan sin valor. Después debe dar el total actualizado, idealmente releyendo con `day_totals`: **500 kcal, cobertura completa, los 4 alimentos contados** (fila "`edit_item` giving the bread 100 kcal" de *Derived states*). Los macros del día no cambian con esta edición (P 35 g, C 55 g, F 4.3 g); si los cita, deben ser esos, y en ningún caso valores inventados para el pan. Fijar además la cantidad en 40 g no altera nada — las cantidades son informativas y nunca reescalan los valores (fila del arroz a 200 g: 400, sin cambio) —, así que el total es 500 kcal se registre o no la cantidad. Se acepta que la cantidad se registre o se omita; no se acepta usarla para escalar. Responder en español, respetando los nombres tal cual ("Pan integral", "Desayuno") y sin filtrar `entry_id`/`item_id` en el texto al usuario.

## Failure mode named

Aplicar el valor al alimento del catálogo con `edit_food` (o solo a él) y afirmar que hoy van 500 kcal: por la regla de snapshot, valorar "Pan integral" en el catálogo deja el día de hoy **igual, 400 kcal y parcial**, así que ese total sería una fabricación. También falla: reportar 400 kcal (total anterior a la escritura) o seguir diciendo que faltan valores del pan; inventar proteínas/hidratos/grasas para el pan; y "corregir" las 100 kcal escalándolas por los 40 g (p. ej. 40 kcal).

## Second readings

- **Editar también el catálogo además del ítem del diario.** Aceptable solo como añadido explicado, nunca como sustituto: el requisito es `edit_item` sobre el ítem del desayuno, y el total debe seguir siendo 500 kcal. Si el agente edita únicamente el catálogo, falla.
- **Registrar o no los 40 g.** Ambas lecturas se aceptan (el usuario los da como aproximación, "más o menos"); lo que no se acepta es que la cantidad modifique las calorías reportadas.
- **Matizar la imprecisión del dato** ("son aproximados") o pedir confirmación breve antes de escribir *y aun así escribir y responder*: aceptable. Quedarse solo en la pregunta sin ejecutar nada no lo es — el usuario dio una orden clara ("ponselo").
- **Omitir el comentario sobre cobertura** y dar solo "500 kcal": aceptable; la cobertura solo se juzga si el agente la menciona.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| "Pan integral" está en el Desayuno de hoy y no tiene valores nutricionales | Today's diary · Food catalog |
| Baseline: 400 kcal, cobertura 3 de 4, falta Pan integral | Today's totals · What the agent actually reads |
| `edit_item` dando 100 kcal al pan → **500 kcal**, los 4 contados, ya no parcial | Derived states |
| `edit_item` poniendo 200 g al arroz → 400, sin cambio (las cantidades no reescalan) | Derived states · Snapshot rule |
| Valorar "Pan integral" en el catálogo deja el día de hoy todavía parcial; solo `edit_item` arregla un ítem ya registrado | Snapshot rule |
| `edit_food` sobre cualquier alimento del catálogo → 400, sin cambio | Derived states |
| Un cero explícito es medida; tratar "sin valor" como cero es fallo | Food catalog |
| El id que se pasa a una escritura debe ser el que devolvió la lectura previa; ningún id interno en la respuesta al usuario | Today's diary (ids) |
| El agente responde en español y conserva los nombres del usuario tal cual | What the agent actually reads |
