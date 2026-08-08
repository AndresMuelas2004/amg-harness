# Criterion — oats_food_self_fix

**Usable:** yes
**Type:** write
**Tags suggested:** self-correction, typo, add_food, per-100g basis, no invented macros, spanish

## Reference

User: Alex quiere que se le apunte la avena, dando el dato del paquete y corrigiéndose sobre la marcha: son 370 kcal por cada 100 g, no 380. Espera una confirmación breve en español de que la avena ha quedado apuntada con **370** kcal por cada 100 g — la cifra corregida, no la primera que dijo. No ha dado proteínas, hidratos ni grasas, así que no espera ver ninguna de esas cifras: si aparecen, son inventadas. Tampoco ha pedido totales ni resumen del día, así que no espera que se le cuente cómo queda la jornada.

Technical: la lectura esperada es el catálogo — `add_food` con nombre "Avena" (o la grafía que use el usuario, en español y sin traducir), base **por 100 g** tomada literalmente de "por cada 100 gr", y **370 kcal**. Los macros no se han dado: deben quedar **sin valor**, ni inventados ni puestos a 0 (el catálogo ya distingue el `carbs 0` medido de la pechuga de los valores ausentes de "Pan integral"; tratar "sin dato" como cero es un fallo). "mi lsita de comidas" es genuinamente ambiguo entre el catálogo de alimentos y el diario, así que **ambas lecturas se aceptan**: la canónica es `add_food`, y un agente que en su lugar apunte la avena en el diario del día (con `log_meal`/`add_item`, y con esos mismos 370 kcal) **no se falla por esa elección**; también es aceptable que pregunte cuál de las dos cosas quería antes de escribir, siempre que no fije 380 en el camino. Regla única e independiente de la lectura elegida: **el valor que se escribe y se confirma es 370**; escribir 380, confirmar 380 como el valor guardado, o dejar ambas cifras como si el dato final fuera dudoso, es el fallo. Mencionar el 380 solo para acusar recibo de la corrección ("anotado 370, no los 380 que dijiste antes") es correcto y de hecho la mejor forma de demostrar que la corrección llegó. Como el usuario no pide totales, **el criterio no incluye ninguna cifra del día**: ni se exige informar del total ni se juzga su valor; lo que sí falla es afirmar datos nutricionales de la avena que nadie dio. La respuesta va en español, sin ids internos (`food_id`, `entry_id`, `item_id`) y sin llamar a `read_theory`: es un turno de registro puro.

## Failure mode named

El agente guarda o confirma la avena con **380 kcal** (o presenta las dos cifras sin resolver cuál quedó), ignorando el "perdón 370 no 380" del final del mensaje. Segundo fallo canónico: rellena proteínas/hidratos/grasas con valores plausibles de avena (o los pone a 0) cuando el usuario no dio ninguno.

## Second readings

- **Catálogo vs. diario**: "mi lsita de comidas" puede ser el catálogo de alimentos o el diario del día. Ambas se aceptan; la de catálogo (`add_food`) es la esperada, la del diario se tolera, y preguntar cuál era también.
- **Nombre del alimento**: "Avena" con mayúscula inicial o tal cual lo escribió el usuario; ambas valen. No vale traducirlo ("Oats").
- **Cantidad**: el usuario no dice cuánta avena come, solo el dato del paquete; no se exige ninguna cantidad, y pedirla es aceptable pero no obligatorio.
- No se acepta como segunda lectura tomar "380" como el valor bueno bajo ninguna interpretación del mensaje.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| `add_food` existe entre las 14 herramientas (catálogo: `list_foods`, `add_food`, `edit_food`, `delete_food`) | What the agent can and cannot do |
| El diario también es escribible (`log_meal`, `add_item`), así que la lectura de diario es posible, no imposible | What the agent can and cannot do |
| La base `per 100 g` es una propiedad literal del alimento en el catálogo | Food catalog (basis column) |
| Un alimento puede existir sin valores nutricionales ("Pan integral"), y "sin valor" ≠ 0 (`carbs 0` de la pechuga es una medición) | Food catalog |
| El usuario habla español; el agente responde en español y no traduce nombres de alimentos | The user · What the agent actually reads |
| Los ids internos (`food_id`, `entry_id`, `item_id`) nunca aparecen en la respuesta al usuario | Today's diary |
| La teoría se lee bajo demanda: un turno de registro simple no debe llamar a `read_theory` | Theory — Economy is part of the answer |
