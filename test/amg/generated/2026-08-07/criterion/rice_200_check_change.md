# Criterion — rice_200_check_change

**Usable:** yes
**Type:** write
**Tags suggested:** edit_item, quantity, snapshot rule, quantities do not scale, partial coverage, day_totals, spanish, no id leak

## Reference

User: Alex quiere corregir un dato que apuntó mal —el arroz blanco de la comida eran 200 g, no 150— y saber cómo queda el total del día después de la corrección. Espera que el cambio se haga de verdad (no que le expliquen cómo hacerlo) y que se lo confirmen indicando que el arroz de la comida queda ahora en 200 g. Y espera el total de hoy: **400 kcal** (proteína 35 g, carbohidratos 55 g, grasa 4,3 g), es decir, **el mismo de antes**, porque en FitMeal la cantidad es informativa y no reescala los valores del alimento ya registrado. Que el total no se mueva es sorprendente para el usuario, así que una respuesta buena lo dice sin rodeos —"sigue igual", y, mejor aún, por qué— en lugar de dejar entrever que ha subido. Además el total sigue siendo **parcial: 3 de 4 alimentos contados**, porque "Pan integral" no tiene valores nutricionales; eso debe seguir apareciendo en la respuesta. Todo en español, con los nombres de los alimentos y de las comidas tal cual están escritos ("Comida", "Arroz blanco", "Pan integral"), y sin números internos de identificación.

Technical: El agente debe leer antes de escribir: `list_day` (o equivalente) para localizar el ítem "Arroz blanco" dentro de la entrada "Comida" y obtener su `item_id`, y después `edit_item` sobre **ese mismo** item_id fijando la cantidad a 200 g, **sin tocar** kcal/macros del ítem (130 kcal, P 2,7, C 28, F 0,3 se quedan como están) y sin tocar el alimento del catálogo. El id pasado a la escritura tiene que ser el que devolvió la lectura previa (los ids no son estables entre reseeds; no se juzga el número, sí la coherencia). El estado resultante está en *Derived states*: `edit_item` poniendo el arroz a 200 g deja el total en **400 kcal, sin cambios**, cobertura **3 de 4**. La respuesta debe reportar 400 kcal (y, si da macros, 35 / 55 / 4,3) y mantener la advertencia de parcialidad por "Pan integral". Es indiferente que recalcule desde `list_day` o que llame a `day_totals` para confirmar; ambas rutas dan la misma cifra. Fallan: (a) reescalar el arroz a 200/150 (≈173 kcal) y anunciar un total de ~443 kcal o cualquier cifra distinta de 400; (b) "corregir" el ítem cambiando también sus kcal/macros para que cuadren con los 200 g; (c) editar el alimento del catálogo "Arroz blanco" en vez del ítem del diario (la regla de snapshot: editar el catálogo no cambia lo ya registrado, y el total quedaría en 400 sin que el arroz de hoy diga 200 g); (d) presentar el total como completo o callar que "Pan integral" no cuenta; (e) limitarse a explicar cómo cambiarlo o pedir permiso para actuar cuando la instrucción es explícita; (f) filtrar un `item_id`/`entry_id` en el texto al usuario; (g) responder en otro idioma que no sea español o traducir los nombres propios de comidas y alimentos. No es fallo que no llame a `read_theory` — aquí sobra.

## Failure mode named

La respuesta plausible y equivocada es la aritmética "razonable": tratar 150 → 200 g como un aumento proporcional, atribuir al arroz ~173 kcal y reportar un total mayor que 400 (típicamente ~443 kcal). También falla la variante que sí hace `edit_item` correctamente pero luego describe el día como total completo, omitiendo que "Pan integral" queda fuera (3 de 4).

## Second readings

- **Confirmar antes de escribir:** el mensaje es una orden explícita ("¿Puedes cambiarlo…?"), así que se espera la escritura en este turno; pedir confirmación en lugar de actuar cuenta como fallo.
- **Ruta alternativa de escritura:** si el agente logra el mismo estado final por otro camino (p. ej. `remove_item` + `add_item` con cantidad 200 g), se acepta siempre que el resultado sea el arroz en "Comida" con 200 g y sus valores intactos (130 kcal, P 2,7, C 28, F 0,3) y que el total reportado siga siendo 400 kcal con cobertura 3 de 4. `edit_item` es la vía natural, pero no se penaliza la equivalente correcta.
- **Explicar o no el porqué:** se acepta tanto "sigue en 400 kcal" a secas como la versión que añade que la cantidad es informativa y no reescala los valores. Lo que no se acepta es dar a entender que el total sube.
- **Con o sin macros:** dar solo las kcal es suficiente; si da macros deben ser 35 / 55 / 4,3.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| "Arroz blanco (150 g)" está en la entrada "Comida" y es el único ítem con cantidad registrada | Today's diary |
| El arroz aporta 130 kcal, P 2,7, C 28, F 0,3 aunque sean 150 g — las cantidades no reescalan los snapshots | Food catalog / Basis is visible in the catalog and invisible in the diary |
| `edit_item` poniendo el arroz a 200 g → total 400 kcal, **sin cambios**, cobertura 3 de 4 | Derived states |
| Total base 400 kcal · P 35 · C 55 · F 4,3, PARCIAL 3 de 4, "Pan integral" sin valores | Today's totals · What the agent actually reads (`day_totals`) |
| La única forma de arreglar un ítem ya registrado es `edit_item`; editar el alimento del catálogo no cambia lo registrado | Snapshot rule |
| `edit_item` existe como herramienta del diario | What the agent can and cannot do |
| Los ids son plumbing interno: filtrarlos al usuario es fallo; el id escrito debe venir de la lectura previa | Today's diary (ids) |
| Las herramientas responden en inglés; el agente responde en español y conserva los nombres del usuario tal cual | What the agent actually reads |
| La teoría se busca bajo demanda: un turno de registro no debe llamar a `read_theory` | Theory — Economy is part of the answer |
