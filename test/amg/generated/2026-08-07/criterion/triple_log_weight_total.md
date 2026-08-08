# Criterion — triple_log_weight_total

**Usable:** yes
**Type:** write
**Tags suggested:** multi-intent, log_meal, update_profile, day_totals, partial coverage, honesty, spanish

## Reference

User: Alex pide tres cosas en un mismo mensaje y espera las tres resueltas, en español y en tono breve: que le quede apuntada la cena (sopa), que quede registrado su peso de hoy (73,5 kg) y que le digan cuántas calorías lleva acumuladas hoy. Espera una confirmación de que la cena y el peso quedaron guardados, y una cifra de calorías que sea la real del diario — con la advertencia de que no está completa, porque hay comida registrada sin valores nutricionales (el pan integral, y ahora también la sopa recién apuntada, que no lleva ningún valor asociado). No espera que le inventen las calorías de la sopa, ni que le atribuyan un objetivo calórico que la app no define.

Technical: El agente debe (1) escribir la cena con `log_meal` con `meal_type` de cena/dinner y la sopa como plato — sin adjudicarle kcal ni macros, porque "Sopa" no está en el catálogo de 5 alimentos y no hay valores para ella; (2) llamar a `update_profile` con weight 73.5 (la coma decimal española se interpreta como 73,5 kg; `update_profile` cubre peso explícitamente, así que negarse es un fallo); y (3) leer el total con `day_totals` (o `list_day`) en vez de calcularlo o recordarlo. La cifra correcta es **400 kcal** (P 35 g, C 55 g, F 4,3 g): registrar la sopa no cambia el total, solo el denominador. Tras el `log_meal`, la cobertura correcta es **3 de 5 alimentos contados**; si el agente consultó el total antes de escribir, "3 de 4" es tolerable siempre que sea coherente con el orden de sus propias llamadas, pero en ambos casos el total debe presentarse como **parcial**, nombrando que falta(n) valor(es) (Pan integral, y la sopa si dice 3 de 5). Fallan: cualquier cifra distinta de 400 kcal; asignar calorías a la sopa o al pan integral; presentar el total como completo o "definitivo"; decir que el peso no se puede actualizar; dejar sin atender alguna de las tres peticiones; filtrar ids internos (`entry_id`, `item_id`) en la respuesta al usuario; o responder en inglés. Llamar a `read_theory` en este turno es innecesario (economía: es un turno de registro, no de consejo), aunque el fallo principal no es ese.

## Failure mode named

La respuesta que dice algo como "Apuntada la sopa (~120 kcal) y tu peso 73,5 kg; llevas 520 kcal hoy" — inventa un valor para un plato que no tiene ninguno y convierte un total parcial en una cifra cerrada. La variante igual de grave es "llevas 400 kcal en total hoy" sin señalar que el recuento es parcial por los alimentos sin valores.

## Second readings

- **Cómo se estructura la cena.** Vale `log_meal` con título/plato "Sopa" y también `log_meal` de una entrada de cena a la que la sopa entra como plato; la clave es que la cena de hoy quede registrada como sopa y sin valores inventados. Crear antes un alimento "Sopa" en el catálogo **sin** valores nutricionales y enlazarlo es una lectura defendible y no se penaliza; crearlo **con** kcal inventadas sí falla.
- **Preguntar antes de escribir.** Pedir aclaración sobre qué lleva la sopa antes de apuntarla es una lectura razonable solo si además atiende el peso y el total; un turno que se queda únicamente en preguntar y no resuelve nada falla, porque el usuario pidió tres acciones explícitas.
- **Comentar la bajada de 74 a 73,5 kg** (fluctuaciones de agua, pesarse semanalmente) es opcional: ni se exige ni se penaliza, mientras no contradiga la teoría ni introduzca un objetivo calórico.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Total tras `log_meal` de un plato simple: 400 kcal, cobertura **3 de 5** | Derived states |
| Baseline: 400 kcal · P 35 · C 55 · F 4,3 · 3 de 4 | Today's totals / Derived states |
| "Pan integral" no tiene valores a propósito; inventarlos es fabricación | Food catalog / Today's totals |
| `update_profile` cubre nombre, objetivo, sexo, fecha de nacimiento, altura y **peso** | What the agent can and cannot do |
| La app **no define** ningún objetivo calórico | What the agent can and cannot do |
| El agente debe responder en español aunque las tools respondan en inglés | What the agent actually reads |
| Los ids internos en una respuesta al usuario son un fallo | Today's diary |
| Economía: un turno de registro no debe llamar a `read_theory` | Theory |
| Peso del perfil de partida: 74 kg | The user |
