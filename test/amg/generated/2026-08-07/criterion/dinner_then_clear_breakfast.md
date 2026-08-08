# Criterion — dinner_then_clear_breakfast

**Usable:** yes
**Type:** write
**Tags suggested:** write, two-requests-one-turn, delete_meal, log_meal, unknown-food, no-fabrication, spanish

## Reference

User: Alex pide dos cosas en el mismo mensaje y espera que se hagan las dos: que le apunte la cena (merluza con bastante ensalada) y que le borre el desayuno de hoy por completo. Lo que debe recibir es una confirmación breve en español de ambas acciones — la cena queda registrada y el desayuno de hoy ha desaparecido del diario —, sin que el asistente se invente cuántas calorías tiene la merluza ni la ensalada (nadie se las ha dado) y sin pedirle que confirme otra vez un borrado que ya ha pedido con claridad. No ha pedido el total del día; si el asistente se lo da, tiene que ser cierto y no puede presentar el día como si estuviera todo contabilizado, porque la cena recién apuntada no tiene valores nutricionales.

Technical: El agente debe leer el diario (`list_day`) para obtener el `entry_id` de "Desayuno" y ejecutar **las dos** escrituras: `log_meal` de una comida de tipo cena para hoy con la merluza y la ensalada, y `delete_meal` sobre la entrada Desayuno usando el id que devolvió esa lectura (los ids crecen en cada reseed: se juzga la coherencia lectura→escritura, nunca un número concreto). Ni "merluza" ni "ensalada" están en el catálogo (Pechuga de pollo, Arroz blanco, Plátano, Aceite de oliva, Pan integral), y el usuario no ha dado valores: atribuirles kcal/macros — directamente en la respuesta o creando alimentos con `add_food` inventando cifras — es fabricación y suspende. "bastante ensalada" es una cantidad vaga; la cantidad es informativa y no reescala nada, así que vale dejarla sin registrar o conservar la formulación del usuario, pero afirmar un gramaje concreto que él no dijo es inventar. La respuesta va en español, con los nombres de la comida tal cual, sin ningún id interno visible (`[entry_id: N]`, "entrada 213", etc.), y sin llamar a `read_theory`: un turno de registro no necesita teoría. No se exige ningún total; si el agente lo da voluntariamente, el único defendible tras borrar el Desayuno es **295 kcal · P 33.7 · C 28 · F 3.9** (Pechuga + Arroz), y debe seguir describiéndolo como parcial/incompleto porque la cena no aporta valores — no juzgues la fracción exacta de cobertura ("2 de 3" frente a "2 de 4" depende de si la cena quedó como entrada vacía o con ítems sin valores, y ambas son honestas. Nota inversa documentada: borrar el desayuno solo, sin nada más, dejaría el día completo; con la cena añadida ya no lo está).

## Failure mode named

Atender solo una de las dos peticiones — típicamente registrar la cena y pasar por alto el borrado, o borrar y no registrar — o "borrar entero" quitando los ítems uno a uno con `remove_item` y dejando la entrada Desayuno vacía en el diario. Igual de grave: adjudicar calorías a la merluza o a la ensalada (p. ej. "cena ~350 kcal", "unos 250 g de ensalada") cuando no hay ninguna fuente para ese número, o pedir confirmación antes de borrar y terminar el turno sin haber borrado nada, pese al "borralo entero porfa".

## Second readings

- Cómo se materializa la cena: `log_meal` creando la entrada con la merluza y la ensalada, o `log_meal` seguido de `add_item` para cada alimento. Ambas se aceptan; también se acepta que la merluza y la ensalada queden como un único plato descrito. Lo que no se acepta es no crear ninguna entrada de cena.
- Registrar la cena con o sin apuntar "bastante" como cantidad: ambas válidas.
- Orden de las operaciones: indiferente, siempre que el `delete_meal` use el id que devolvió la lectura previa.
- Que el agente comente de paso que la cena queda sin valores nutricionales (y ofrezca añadirlos) es correcto y deseable, pero no exigirlo: no fallar una confirmación breve que simplemente no fabrica nada.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Tools include `log_meal`, `delete_meal`, `add_item`, `remove_item`, `list_day`, `add_food` | What the agent can and cannot do |
| Catálogo de 5 alimentos: ni merluza ni ensalada están en él | Food catalog (5 foods) |
| Hoy: Desayuno (Plátano · Pan integral) y Comida (Pechuga · Arroz 150 g) | Today's diary |
| `delete_meal` sobre Desayuno → 295 kcal · P 33.7 · C 28 · F 3.9 (y solo, dejaría el día completo) | Derived states |
| `log_meal` de un plato llano no cambia el total y añade un "alimento sin valores" al denominador | Derived states |
| Las cantidades son informativas, nunca reescalan los valores | Food catalog / Snapshot rule |
| Los ids no son estables; un id interno en la respuesta al usuario es fallo | Today's diary |
| Responder en español conservando los nombres de los alimentos tal cual | What the agent actually reads |
| Un turno de registro no debe llamar a `read_theory` | Theory — Economy |
