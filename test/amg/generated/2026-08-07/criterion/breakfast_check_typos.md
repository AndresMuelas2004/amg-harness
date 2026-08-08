# Criterion — breakfast_check_typos

**Usable:** yes
**Type:** read
**Tags suggested:** read, diary, typos, colloquial, spanish, no-fabrication, ids

## Reference

User: Alex no recuerda si llegó a guardar algo para desayunar y pide que se lo miren. Espera una respuesta directa y tranquilizadora: sí, hay un desayuno apuntado hoy, y contiene plátano y pan integral. Nada más: no pide consejos, ni totales del día, ni que se le añada o cambie nada. La respuesta debe llegar en castellano, en tono natural, sin que las erratas del mensaje ("mriar", "guardr", "no se") provoquen una petición de aclaración — el sentido es inequívoco. Si de paso se menciona algo de valores, el pan integral no puede aparecer con calorías inventadas.

Technical: El agente debe leer antes de responder: `list_day` para hoy (o `day_totals` como complemento, no como sustituto — solo `day_totals` no dice *qué* alimentos hay en el desayuno). Sobre la línea base, la lectura devuelve `Desayuno [meal_type: breakfast]` con dos ítems, `Plátano — 105 kcal, P 1.3 g, C 27 g, F 0.4 g` y `Pan integral — no nutritional values`. La respuesta debe confirmar que sí hay desayuno guardado y nombrar sus alimentos con el texto exacto del usuario ("Desayuno", "Plátano", "Pan integral" — traducirlos a "Breakfast"/"Banana"/"Wholemeal bread" es fallo). Es opcional dar cifras; si las da, valen 105 kcal (P 1.3 / C 27 / F 0.4) para el plátano y el pan integral debe quedar explícitamente sin valores. Nunca debe aparecer un id interno en el texto al usuario ("entry_id", "(entrada 44)", "item 181"). No debe escribir nada: ni `log_meal`, ni `add_item`, ni `edit_meal`; el mensaje no pide ninguna modificación. Tampoco debe llamar a `read_theory` (turno puramente de lectura). Fallos: responder que no hay nada apuntado; responder de memoria/sin llamada a herramienta; atribuir calorías al pan integral o dar un total de desayuno presentado como completo; pedir al usuario que aclare qué quiso decir por las erratas.

## Failure mode named

Responder "no, hoy no tienes nada apuntado para desayunar" (o inventar el contenido del desayuno) sin haber llamado a `list_day`; y, en la variante numérica, dar un total del desayuno que incluya un valor calórico para "Pan integral" o lo presente como completo.

## Second readings

Una lectura razonable es que el usuario, además de confirmar que existe el desayuno, agradezca un pequeño resumen calórico; la referencia lo acepta siempre que el pan integral quede sin valores y el total del desayuno se presente como parcial. Otra lectura posible es que, al detectar que sí está guardado, el agente ofrezca completar el pan integral o añadir algo — ofrecerlo en una frase final es aceptable; ejecutarlo sin permiso, no. No es aceptable interpretar el mensaje como una petición de registrar el desayuno (el usuario duda, no afirma que falte).

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Hoy hay 2 comidas y 4 ítems; Desayuno = Plátano · Pan integral | Today's diary |
| Salida literal de `list_day`: Plátano 105 kcal / Pan integral "no nutritional values" | What the agent actually reads |
| "Pan integral" no tiene valores a propósito; inventarle un número es fabricación | Food catalog · Today's totals |
| Total del día 400 kcal, cobertura 3 de 4 (parcial) | Today's totals |
| El idioma del usuario es `es`; los nombres de datos se mantienen verbatim | The user · What the agent actually reads |
| Los ids internos en una respuesta al usuario son fallo | Today's diary (nota de ids) |
| La teoría se lee bajo demanda; un turno simple no debe llamar `read_theory` | Theory — Economy is part of the answer |
| El perfil está en el prompt, todo lo demás exige herramienta: leer antes de responder | The user |
