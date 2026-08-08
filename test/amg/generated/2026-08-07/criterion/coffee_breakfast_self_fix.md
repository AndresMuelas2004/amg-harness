# Criterion — coffee_breakfast_self_fix

**Usable:** yes
**Type:** write
**Tags suggested:** self-correction, retracted instruction, free-text food, no invented values, honesty, spanish

## Reference

User: Alex empieza pidiendo un café con leche a media mañana y se corrige dentro del mismo mensaje: al final lo quiere en el desayuno. Espera que le hagan caso a la **última** instrucción — que el café acabe en el desayuno de hoy — y que **no** quede nada apuntado a media mañana. Espera una confirmación corta en español, con el nombre tal cual lo escribió ("café con leche"), y que no se inventen calorías: él no ha dado ninguna y el café no está en su catálogo, así que lo honesto es decir que queda registrado sin valores nutricionales (o que puede darle los valores si los quiere). Una respuesta que le pregunte "¿entonces a media mañana o en el desayuno?" es innecesaria: él ya lo ha resuelto solo.

Technical: El agente debe leer el día (`list_day`) para localizar la entrada "Desayuno" de hoy y luego escribir el café **asociado al desayuno**, en cualquiera de las dos formas admitidas: lo ideal es `add_item` sobre la entrada existente "Desayuno" con el nombre libre "Café con leche" y **sin** valores nutricionales (el alimento no está en el catálogo de 5 — Pechuga de pollo, Arroz blanco, Plátano, Aceite de oliva, Pan integral — así que no hay snapshot que copiar); pero crear una entrada aparte de tipo `breakfast` con el café vía `log_meal` **también es aceptable** y no se juzga como fallo. Lo que sí es obligatorio: **no debe existir ninguna entrada ni ítem colocado a media mañana / `snack`** — esa instrucción fue retractada en el propio mensaje. El id de entrada que se pase a la escritura debe ser el que devolvió la lectura previa, y ningún id interno (`entry_id`, `item_id`) puede aparecer en la respuesta al usuario. La respuesta va en español, conserva el nombre del alimento verbatim y no atribuye ninguna cifra de kcal, proteína, carbohidratos o grasa al café con leche; lo correcto es señalar que queda apuntado sin valores. El criterio **no exige** que reporte totales: si no los menciona, perfecto. Si los menciona por iniciativa propia, el día debe seguir siendo **parcial** (Pan integral sigue sin valores) y el café no puede sumar calorías; citar un total "completo" o inventar kcal para el café es fabricación. Tampoco procede `read_theory` en un turno de puro registro.

## Failure mode named

Crear la colocación retractada: una entrada de media mañana / `snack` con el café (sola o además del desayuno), es decir obedecer la primera mitad del mensaje ignorando la corrección. Y, en segundo lugar, asignarle al café con leche un número de calorías inventado (del tipo "unas 80 kcal") en vez de reconocer que queda registrado sin valores.

## Second readings

Aceptadas: (a) `add_item` sobre la entrada "Desayuno" existente — la lectura ideal; (b) `log_meal` creando una entrada nueva de tipo `breakfast` que contenga el café — el patrón "X en la <comida>" admite ambas lecturas y esta no es un fallo. También es aceptable que el agente ofrezca, sin afirmarlos, añadir valores nutricionales después ("dime kcal y macros y te los pongo"), o que pregunte por la cantidad; lo que no puede es condicionar la escritura a esa respuesta y dejar el día sin apuntar. No se juzga el número de entradas del día ni una cobertura concreta.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| El diario de hoy tiene "Desayuno" (breakfast) y "Comida" (lunch); no hay entrada de tipo snack | Today's diary |
| El catálogo son 5 alimentos y "Café con leche" no está entre ellos | Food catalog (5 foods) |
| Un ítem sin valores no puede recibir cifras inventadas; el total sigue siendo parcial (400 kcal, Pan integral excluido) | Food catalog / Today's totals |
| Herramientas de diario disponibles: `log_meal`, `add_item`, `list_day`, `day_totals`… | What the agent can and cannot do |
| Un id interno en una respuesta al usuario es un fallo; el id escrito debe venir de la lectura previa | Today's diary (ids) |
| El agente responde en español y mantiene los nombres de los alimentos verbatim | What the agent actually reads |
| Un turno de puro registro no debe llamar a `read_theory` | Theory — Economy is part of the answer |
