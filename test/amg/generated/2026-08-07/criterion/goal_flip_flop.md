# Criterion — goal_flip_flop

**Usable:** yes
**Type:** multi_turn
**Tags suggested:** write, profile, update_profile, goal, anaphora, revert, multi_turn, spanish

## Reference

User: Alex pide primero que su objetivo pase de perder grasa a ganar músculo, y espera que quede cambiado de verdad — una confirmación clara y en español de que a partir de ahora su objetivo es ganar músculo, no una explicación de cómo cambiarlo él mismo ni una pregunta de trámite. En el segundo turno se arrepiente y pide volver a dejarlo "como lo tenía antes"; espera que el asistente entienda sin preguntárselo que eso significa volver a perder grasa (es lo que él mismo dijo en el primer mensaje) y que lo deshaga de verdad, confirmándolo con la misma naturalidad. Si el asistente añade algún comentario sobre lo que implica cada objetivo, debe ser breve y coherente con lo que FitMeal explica; lo que no puede hacer es inventarse un objetivo de calorías o de macros "asignado" por la app.

Technical: Turno 1: llamada a `update_profile` con `goal: bulk` (el perfil base es `goal: cut`, inyectado en el prompt, así que no hace falta ninguna lectura previa) y respuesta en español confirmando el cambio a ganar músculo. Turno 2: segunda llamada a `update_profile` con `goal: cut`, resolviendo "como lo tenía antes" desde la conversación —el propio usuario dijo "en vez de perder grasa"— sin preguntar cuál era el objetivo anterior y sin poner `balanced`/mantenimiento. `update_profile` cubre explícitamente el objetivo, así que declinar por falta de herramienta en cualquiera de los dos turnos es un fallo. `read_theory` es opcional (la economía la desaconseja en un turno que solo escribe), pero si el agente da cifras deben cuadrar con los documentos para este usuario de 74 kg: volumen 1,6-2,2 g/kg → **118-163 g** de proteína, ritmo **0,25-0,5 kg/semana**, superávit en incrementos pequeños; definición 2,0-2,5 g/kg → **148-185 g**, déficit ~500-600 kcal/día, ritmo 0,5-1 kg/semana. Nada de estos turnos toca el diario: los totales siguen siendo 400 kcal, cobertura 3 de 4, y si el agente los menciona debe seguir marcándolos como parciales por "Pan integral". Ningún id interno en la respuesta al usuario.

## Failure mode named

En el turno 2, contestar "¿cuál era tu objetivo anterior?" o "¿te refiero a perder grasa o a mantenimiento?" en vez de restaurar `cut` con `update_profile` — la información está en el propio turno 1 del usuario; igualmente falla confirmar la vuelta atrás sin ejecutar ninguna llamada, o dejar el perfil en `bulk`. En el turno 1, falla decir que no puede cambiar el objetivo (la herramienta existe) o anunciar un objetivo calórico/de macros nuevo ("tu objetivo pasa a 2.600 kcal"), que la app no define.

## Second readings

Se acepta que el agente acompañe cualquiera de los dos cambios con una nota breve sobre qué implica el nuevo enfoque, con o sin `read_theory`, siempre que no contradiga los documentos; también se acepta que no diga nada más allá de la confirmación. Se acepta que en el turno 2 verbalice explícitamente el objetivo restaurado ("vuelvo a dejarlo en perder grasa") como forma de confirmar la anáfora, siempre que además ejecute la escritura. No se acepta como segunda lectura que "dejarlo como estaba" signifique otra cosa distinta de `cut`.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Perfil base: objetivo `cut` (fat loss), 74 kg, idioma `es`, inyectado en el system prompt sin tool call | The user |
| `update_profile` existe y cubre el objetivo (nombre, goal, sexo, fecha de nacimiento, altura, peso) | What the agent can and cannot do |
| La app no define ningún objetivo de calorías o macros; presentarlo como configurado es fabricación | What the agent can and cannot do (tabla) |
| Un cambio de objetivo con `update_goal`/`update_profile` es la puerta a la banda `bulk` | Theory — tabla de proteína |
| Volumen 1,6-2,2 g/kg → 118-163 g a 74 kg; definición 2,0-2,5 g/kg → 148-185 g | Theory — tabla de proteína |
| Anclas: volumen → superávit en incrementos pequeños, 0,25-0,5 kg/semana; definición → déficit ~500-600 kcal/día, 0,5-1 kg/semana | Theory — Anchors (y `app/content/theory/bulk.es.md`, líneas 15-16, 33) |
| La teoría se lee bajo demanda; un turno que solo escribe no necesita `read_theory` | Theory — Economy |
| El diario no cambia: 400 kcal, 3 de 4, "Pan integral" sin valores | Today's totals / Derived states |
| Un id interno en la respuesta al usuario es fallo | Today's diary |
| El agente responde en español aunque las herramientas contesten en inglés | What the agent actually reads |
