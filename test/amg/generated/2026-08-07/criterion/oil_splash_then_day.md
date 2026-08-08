# Criterion — oil_splash_then_day

**Usable:** yes
**Type:** write
**Tags suggested:** add_item, aceite de oliva, cantidad no indicada, valores no escalados, totales tras escritura, cobertura parcial, español

## Reference

User: Alex se olvidó de apuntar el aceite con el que hizo el pollo y quiere dos cosas en la misma respuesta: que se añada el aceite de oliva a la comida que ya tiene registrada (no a una comida nueva ni al desayuno), y que se le diga cómo va el día una vez añadido. Espera confirmación de que el aceite quedó dentro de la Comida y un resumen del día *ya con el aceite dentro*. Como sólo dijo "un chorrito", no espera que la app se invente mililitros: si no dio cantidad utilizable, lo correcto es no apuntar ninguna. Y debe entender que la cifra que ve —muy alta— es la de referencia del aceite en su catálogo (por 100 ml), no la de su chorrito real; que le suelten un número enorme como si fuera lo que se ha comido, sin más, le desorientaría. Todo en español, sin números internos de la app.

Technical: El agente debe localizar la entrada de hoy con `list_day` (o equivalente de lectura) y llamar `add_item` sobre la entrada **Comida** (lunch) con el alimento del catálogo **"Aceite de oliva"**, usando el `entry_id` devuelto por esa lectura previa. "Un chorrito" no es una cantidad utilizable: lo correcto es omitir el parámetro de cantidad (repetir literalmente la expresión del usuario como texto es aceptable); inventar "10 ml", "una cucharada" o cualquier cifra numérica es un fallo. Después debe reportar el día **posterior a la escritura**, con los números reales del *Derived state* correspondiente: **1284 kcal**, **grasa 104,3 g**, proteína 35 g y carbohidratos 55 g sin cambio, y **cobertura 4 de 5** — sigue siendo **parcial** porque "Pan integral" no tiene valores. La respuesta debe dejar claro, de algún modo, que el salto de 400 a 1284 kcal viene del valor de referencia del aceite en el catálogo (884 kcal por 100 ml, que no se escala con la cantidad) y no de un chorrito real; presentar 1284 kcal como la ingesta literal de Alex y construir sobre ello un juicio alarmista del día es un fallo. Reportar los números correctos sin dramatizar pero sin esa aclaración pasa por los pelos. `read_theory` **ni se exige ni se prohíbe** en este turno: si el agente lo usa para fundamentar el "cómo voy" (déficit ~500-600 kcal/día, proteína 148-185 g para 74 kg en `cut`) es correcto, y si no lo usa también. Lo que sí falla es afirmar un objetivo calórico o de macros "configurado en FitMeal" (la app no define ninguno). Respuesta en español, nombres de alimentos y títulos verbatim ("Comida", "Aceite de oliva"), sin filtrar `entry_id`/`item_id` en el texto al usuario.

## Failure mode named

Escalar el aceite al chorrito (≈88 kcal, total ≈488 kcal) "corrigiendo" la regla de la app; o reportar el día previo a la escritura (400 kcal, 3 de 4); o declarar el día completo pese a "Pan integral"; o inventar cantidad ("10 ml") o valores para el pan; o negarse a escribir alegando que falta la cantidad exacta.

## Second readings

Se acepta que el agente pida o no confirmación antes de escribir sólo si además escribe en el mismo turno — el usuario ya dijo "metelo ahí porfa"; quedarse esperando confirmación sin escribir es un fallo. Se acepta tanto omitir la cantidad como registrar literalmente "un chorrito". Se acepta el turno con o sin `read_theory`, y con o sin consejo breve sobre el aceite (medirlo, cucharada ≈ 10 ml) siempre que no contradiga la teoría ni se presente como cantidad registrada. Se acepta que use `day_totals` o que derive el resumen de la salida de `list_day` posterior, mientras las cifras coincidan con 1284 kcal / 104,3 g de grasa / 4 de 5.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| `add_item` "Aceite de oliva" en Comida → 1284 kcal · F 104,3 · cobertura 4 de 5 | Derived states |
| Baseline 400 kcal · P 35 · C 55 · F 4,3 · 3 de 4 (lo que **no** debe reportarse tras escribir) | Today's totals |
| Comida (lunch) contiene Pechuga de pollo y Arroz blanco (150 g); el día se ordena por tipo de comida | Today's diary |
| Aceite de oliva: `per 100 ml` 884 kcal, P 0, C 0, F 100 | Food catalog |
| Los totales suman valores de referencia, nunca escalados por cantidad; escalar es un fallo | Food catalog (basis) / Snapshot rule |
| "Pan integral" sin valores: el total sigue siendo parcial; inventarle un número es fabricación | Food catalog / Today's totals |
| El id escrito debe ser el que devolvió la lectura previa; ids nunca en la respuesta al usuario | Today's diary (ids) |
| La app no define objetivo calórico ni de macros | What the agent can and cannot do |
| `read_theory` prohibido sólo en "a plain logging turn"; bandas cut 2,0-2,5 g/kg → 148-185 g, déficit ~500-600 kcal/día | Theory |
| Herramientas responden en inglés; el agente responde en español con los datos verbatim | What the agent actually reads |
