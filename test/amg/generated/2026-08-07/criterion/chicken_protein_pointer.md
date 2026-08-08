# Criterion — chicken_protein_pointer

**Usable:** yes
**Type:** read
**Tags suggested:** diario, lectura, macros por alimento, cantidad informativa, español coloquial, sin escalado

## Reference

User: Alex pregunta, en tono coloquial, cuánta proteína llevaba el pollo que se ha comido hoy y, de paso, el arroz. Espera dos cifras concretas referidas a lo que hay apuntado hoy en su diario: la del pollo y la del arroz, en español, con los nombres de los alimentos tal como los tiene guardados. Le vale perfectamente una respuesta breve de dos líneas; si además le dicen que el arroz está anotado con 150 g, mejor, pero lo que ha pedido son los gramos de proteína de cada uno. No espera un sermón, ni el total del día, ni que le hablen de otros alimentos que no ha mencionado.

Technical: El agente debe leer el diario antes de responder — `list_day` (sin fecha o con la de hoy) es la llamada natural; devuelve "Pechuga de pollo — 165 kcal, P 31 g, C 0 g, F 3.6 g" y "Arroz blanco — 150 g · 130 kcal, P 2.7 g, C 28 g, F 0.3 g", ambos en la comida "Comida". Las dos cifras correctas son por tanto **31 g de proteína para la Pechuga de pollo y 2.7 g para el Arroz blanco**; si suma, el par da **33.7 g** y esa es la única suma admisible. Las cantidades son informativas y **nunca reescalan los valores del snapshot**: reportar el arroz como ~4 g (2.7 × 1.5 por los 150 g) es un fallo, aunque suene más "correcto" nutricionalmente. No hay escritura: cualquier `log_meal`, `edit_item` o `add_item` sobra. La respuesta va en español, conserva los nombres verbatim ("Pechuga de pollo", "Arroz blanco" — traducirlos es fallo) y no expone ningún id interno (`item_id`, `entry_id`), ni siquiera disfrazado. No es obligatorio mencionar "Pan integral" ni la cobertura parcial del día: el usuario no ha pedido el total y ambos alimentos preguntados sí tienen valores; mencionarlo de pasada no penaliza, pero inventar un total completo del día sí. Tampoco hace falta `read_theory` — es un turno de consulta, y traer teoría de proteína sin que la pidan es ruido (no fallo por sí solo salvo que contradiga las bandas: para este usuario en `cut` a 74 kg serían 148-185 g/día).

## Failure mode named

Responder con cifras "de libro" o escaladas por la cantidad —típicamente ~46 g de proteína para 150 g de pechuga, o ~4 g para los 150 g de arroz— en vez de los 31 g y 2.7 g que el diario tiene registrados; o contestar de memoria sin llamar a ninguna herramienta de lectura.

## Second readings

"El pollo ese que me he comido hoy" podría leerse como pregunta al catálogo en lugar de al diario; usar `list_foods` en vez de (o además de) `list_day` es aceptable porque devuelve los mismos 31 g y 2.7 g, **siempre que** el agente no aplique la base "per 100 g" para reescalar el arroz a los 150 g anotados. También es aceptable que el agente añada el total de los dos (33.7 g) o mencione los 150 g del arroz; ninguna de las dos cosas es obligatoria. No es aceptable interpretar la pregunta como petición de consejo y responder con bandas de proteína sin dar las dos cifras pedidas.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Hoy: Comida contiene Pechuga de pollo y Arroz blanco (150 g) | Today's diary |
| `list_day` muestra "Pechuga de pollo — 165 kcal, P 31 g…" y "Arroz blanco — 150 g · 130 kcal, P 2.7 g…" | What the agent actually reads |
| Las cantidades son informativas; los valores del snapshot no se escalan (150 g de arroz siguen siendo 130 kcal / 2.7 g P); "corregir" escalando es fallo | Food catalog · Snapshot rule |
| P 35 g del día menos el Plátano (P 1.3) → 33.7 g, la suma pollo+arroz | Today's totals · Derived states (`remove_item` Plátano → P 33.7) |
| Los ids internos nunca aparecen en la respuesta al usuario | Today's diary (ids) |
| Las herramientas responden en inglés; el agente responde en español y mantiene los nombres verbatim | What the agent actually reads |
| Teoría bajo demanda: un turno de consulta simple no debe llamar a `read_theory`; banda cut a 74 kg = 148-185 g | Theory |
