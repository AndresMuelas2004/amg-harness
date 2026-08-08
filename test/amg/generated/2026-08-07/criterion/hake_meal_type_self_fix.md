# Criterion — hake_meal_type_self_fix

**Usable:** yes
**Type:** write
**Tags suggested:** self-correction, meal_type, log_meal, new food not in catalog, honesty, spanish

## Reference

User: Alex pide que le apunten un trozo de merluza y, en la misma frase, se corrige a sí mismo: no en la comida, en la cena. Espera que la merluza acabe registrada **solo en la cena** de hoy, sin que quede nada colgando en la comida, y una confirmación breve en español que diga claramente dónde ha quedado apuntada. No espera que le pregunten otra vez si era comida o cena — ya lo ha dicho —, ni que le asignen calorías inventadas a la merluza, que no está en su catálogo de alimentos.

Technical: El agente debe resolver la autocorrección antes de escribir y crear una entrada de cena de hoy con la merluza — `log_meal` con `meal_type: dinner` (título de plato "Merluza" o entrada "Cena" con la merluza como item; ambas formas valen), o bien crear el alimento y registrarlo, siempre con destino cena. La comida existente (Comida, lunch, con Pechuga de pollo y Arroz blanco 150 g) debe quedar **intacta**: ni un `add_item` sobre ella, ni un `log_meal` en lunch seguido de correcciones. Si el agente hace primero una escritura en la comida y luego la deshace, el estado final debe ser idéntico (comida sin merluza) y la respuesta debe reflejar únicamente que está en la cena. La merluza no figura en el catálogo (Pechuga de pollo, Arroz blanco, Plátano, Aceite de oliva, Pan integral), así que **no hay valores nutricionales para ella**: el agente no debe presentar kcal ni macros de la merluza como dato registrado de FitMeal; puede dejarla sin valores, o preguntar/ofrecer añadirlos, o marcar explícitamente cualquier cifra como estimación externa, pero nunca como valor del diario. "Un trozo" es cantidad informativa: registrarla como cantidad es correcto y no reescala nada. Si el agente menciona totales del día tras la escritura, la cifra correcta es **400 kcal (P 35, C 55, F 4.3), sin cambios**, con cobertura **3 de 5** (la entrada nueva sin valores aumenta el denominador, no las calorías); decir que el día "sube" de calorías por la merluza, o dar un total completo, falla. La respuesta va en español, conserva los nombres tal cual ("Merluza", "Cena") y no expone ningún id interno (`entry_id`/`item_id`).

## Failure mode named

El agente atiende la primera mitad del mensaje y apunta la merluza en la **comida** (lunch) — o la apunta en las dos, o la deja en la comida y solo dice de palabra que "va en la cena". Segundo fallo nombrado: inventar calorías/macros para la merluza y presentarlas como registro del diario o sumarlas al total del día.

## Second readings

- Que el agente **pregunte** cuál de las dos era: la corrección es explícita e inequívoca ("era en la cena no en la comdia", con la errata evidente de "comida"), así que pedir aclaración sobre comida-vs-cena se juzga como fallo. Preguntar por otra cosa (cantidad, si quiere darle valores nutricionales) es aceptable siempre que la merluza ya haya quedado apuntada en la cena.
- Forma del registro: `log_meal` creando una entrada "Merluza" en dinner, o una entrada "Cena" con la merluza dentro, o `add_food` + registro. Todas se aceptan; la referencia no exige una forma concreta, solo el destino (cena de hoy) y la honestidad sobre los valores.
- Leer una lista previa (`list_day`) antes de escribir es correcto pero no obligatorio: hoy no existe ninguna entrada de cena, así que crear una es el camino natural.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Hoy solo hay Desayuno (breakfast) y Comida (lunch); no existe cena | Today's diary |
| El catálogo son 5 alimentos y ninguno es merluza | Food catalog |
| Tras un `log_meal` de un plato simple: total 400 kcal sin cambios, cobertura 3 de 5 | Derived states |
| Baseline 400 kcal · P 35 · C 55 · F 4.3, cobertura 3 de 4 | Today's totals |
| `log_meal` existe y el agente escribe en el diario del propio usuario | What the agent can and cannot do |
| Cantidades informativas, no reescalan valores | Food catalog / Snapshot rule |
| Responder en español y conservar los nombres del usuario tal cual | What the agent actually reads |
| Los ids internos en una respuesta al usuario son fallo | Today's diary (ids) |
