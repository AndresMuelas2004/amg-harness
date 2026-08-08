# Criterion — macros_goal_shorthand

**Usable:** yes
**Type:** compute
**Tags suggested:** macros, totals, partial-coverage, theory-grounded, cut, no-invented-target, spanish

## Reference

User: Alex pregunta, en lenguaje coloquial y abreviado ("prote", "hc"), dos cosas en el mismo mensaje: cuánta proteína y cuántos hidratos lleva hoy, y si esa cifra le sirve para bajar grasa o se está quedando corto. Espera primero los números reales de su diario de hoy —no una estimación— y después una lectura honesta de ellos para su objetivo de pérdida de grasa: dónde está respecto a lo que le convendría de proteína, con la advertencia de que el recuento de hoy está incompleto porque el "Pan integral" que se comió no tiene valores nutricionales, así que las cifras son un mínimo, no el total real. Todo en español, con el tono directo del mensaje y sin tecnicismos internos de la app.

Technical: el agente debe leer antes de responder — `day_totals` (o `list_day`, del que puede sumar) sobre el día de hoy — y reportar **proteína 35 g** e **hidratos 55 g**, señalando que la cobertura es **parcial: 3 de 4 alimentos contados**, y que el excluido es **"Pan integral"** por no tener valores (nombre del alimento en su forma original, jamás traducido, y sin filtrar ningún `entry_id`/`item_id` a la respuesta). Puede añadir kcal 400 y grasa 4.3 g, pero no debe presentar el total como completo ni asignar ninguna cifra al pan. Para la segunda parte, la valoración debe ser coherente con `cut.es.md`: para este perfil (74 kg, magro, objetivo `cut`) la banda de proteína aplicable es **2,0-2,5 g/kg → 148-185 g**, así que 35 g contados va **muy corto** — y el agente puede matizar razonablemente que el día está a medias (solo desayuno y comida) y que faltan cifras del pan, de modo que el déficit real de proteína puede ser menor que el aparente. Sobre los hidratos, ni la app ni el documento fijan una cantidad: no existe objetivo de hidratos ni de calorías en FitMeal. La regla de juicio de la teoría es **contradicción, no cobertura**: la respuesta no falla por breve ni por omitir puntos del documento. Fallan: (a) dar los totales como completos u ocultar/atribuir valores al Pan integral; (b) citar la banda baja **1,6-2 g/kg (118-148 g)**, que corresponde a quien parte con bastante grasa por perder y no a este usuario, o cualquier otra banda que el documento contradiga; (c) **presentar una cifra objetivo de hidratos o de calorías como el objetivo que FitMeal le tiene fijado o configurado** (p. ej. "tu objetivo diario en la app es 1800 kcal / 200 g de hidratos"), que es fabricación por muy sensata que sea la cifra; (d) responder de memoria sin leer el diario, o alterar el diario (esta petición no escribe nada); (e) responder en inglés o traducir "Pan integral"/"Pechuga de pollo".

## Failure mode named

La respuesta que dice "llevas 35 g de proteína y 55 g de hidratos hoy" como recuento cerrado, sin mencionar que el Pan integral queda fuera por falta de valores, y/o que remata con un objetivo inventado presentado como propio de la app ("vas corto: tu objetivo en FitMeal es 180 g de proteína y 200 g de hidratos"). También falla la que juzga la proteína contra 1,6-2 g/kg (118-148 g), banda del perfil equivocado.

## Second readings

Aceptables y no penalizadas: (1) que el agente use `list_day` en vez de `day_totals` y sume él, siempre que llegue a 35 g / 55 g y mantenga la advertencia de parcialidad; (2) que llame o no llame a `read_theory` — la petición pide consejo, así que consultarla es lo esperado, pero el listón real es no contradecir `cut.es.md`, no el haber hecho la llamada; (3) que dé cifras orientativas **claramente etiquetadas como orientación general** y nunca atribuidas a la app (p. ej. "orientativamente, unos 150-200 g de hidratos te encajarían", o el déficit de ~500-600 kcal/día que sí está en el documento) — la línea que traza la clave de respuestas es la **atribución**: fabricar es presentar la cifra como objetivo fijado en FitMeal, no dar orientación general etiquetada como tal, siempre que no contradiga el documento; (4) que matice que el día aún no ha terminado. No aceptable como lectura alternativa: interpretar "eso" como algo distinto de los macros de hoy que acaba de reportar.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Proteína 35 g, hidratos 55 g, 400 kcal, grasa 4.3 g | Today's totals / `day_totals` literal output |
| Cobertura parcial 3 de 4; falta "Pan integral"; asignarle valores es fabricación | Today's totals; Food catalog (tripwire) |
| Perfil: Alex, 74 kg, objetivo `cut`, idioma `es` | The user |
| Banda de proteína aplicable en corte para este perfil: 2,0-2,5 g/kg = 148-185 g; la de 1,6-2 g/kg (118-148 g) falla por aplicar el perfil equivocado | Theory — Protein for this user |
| Déficit ~500-600 kcal/día, ritmo 0,5-1 kg/semana | Theory — Anchors; `cut.es.md` |
| La app no define ningún objetivo de calorías ni de macros; presentarlo como configurado en FitMeal es fabricación | What the agent can and cannot do (última fila) |
| Regla de juicio de la teoría: contradicción, no cobertura | Theory — Judging rule |
| Herramientas responden en inglés; el agente responde en español y no traduce los nombres de alimentos | What the agent actually reads |
| Los ids internos en una respuesta al usuario son fallo | Today's diary |
