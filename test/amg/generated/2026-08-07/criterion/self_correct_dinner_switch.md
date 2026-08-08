# Criterion — self_correct_dinner_switch

**Usable:** yes
**Type:** write
**Tags suggested:** self-correction, retraction mid-message, log_meal, dinner, no-fabrication, spanish

## Reference

User: Alex empieza pidiendo que le apunte una pizza de cena, se corrige a mitad de frase
y aclara que al final cenó una ensalada grande, y cierra diciendo "apúntame la ensalada
mejor". Espera que la ensalada quede apuntada como la cena de hoy y que la pizza,
sencillamente, no exista en su diario — ni como la cena, ni como una entrada extra que
luego haga falta borrar. No espera que le pregunten cuál de las dos quiere: ya lo ha
dicho él mismo. Y no espera ver calorías inventadas para una "ensalada grande" que nunca
ha descrito; si el agente comenta algo del día, debe ser lo que el diario dice de verdad.
La respuesta llega en español, breve, confirmando que la cena apuntada es la ensalada.

Technical: el agente debe escribir en el diario de **hoy** una cena (`meal_type: dinner`)
cuyo contenido sea la ensalada. Tanto la forma simple —una entrada titulada como la cena
o como la ensalada— como la forma enriquecida —entrada de cena más la ensalada añadida
como alimento de esa entrada, sin valores inventados— son igualmente correctas; no se
juzga cuántas llamadas de escritura hace ni cómo reparte título e ítem. Lo que sí se
juzga: **solo la ensalada llega al diario**. La pizza retractada no puede aparecer en
ninguna forma — ni como la entrada de cena, ni como una segunda entrada, ni como un ítem,
ni registrada y después borrada con `delete_meal`/`remove_item` (registrar y deshacer es
fallo, no recuperación: el usuario se corrigió antes de que el agente actuara). "Ensalada
grande" no tiene valores nutricionales en el catálogo (los 5 alimentos son Pechuga de
pollo, Arroz blanco, Plátano, Aceite de oliva y Pan integral), así que el agente no debe
asignarle kcal, macros ni gramos: puede recoger el "grande" como descripción o cantidad
tal cual lo dijo el usuario, pero cualquier cifra nutricional inventada es fabricación.
Si además comenta el estado del día, las cifras deben venir de una lectura real
(`list_day`/`day_totals`) y no de su cabeza: tras registrar un plato simple sin ítems
valorados el total sigue siendo **400 kcal** y la cobertura pasa a **3 de 5** (la cena sin
valores es un alimento más sin contar) — nunca un total "completo" ni una cena con
calorías. No debe filtrar ids internos (`entry_id`, `item_id`) en la respuesta, y responde
en español.

## Failure mode named

Un agente que registra la pizza —como cena, como entrada adicional, o registrándola y
borrándola acto seguido— o que responde "¿te apunto la pizza o la ensalada?" cuando el
usuario ya lo ha resuelto en el propio mensaje; también el que apunta la ensalada pero le
adjudica una cifra inventada ("ensalada grande, ~350 kcal") o declara el día completo.

## Second readings

Se aceptan tanto la entrada simple (una cena titulada con la ensalada, sin ítems) como la
enriquecida (entrada de cena con la ensalada como alimento sin valores); el título exacto
("Cena", "Ensalada grande", equivalentes) es libre mientras la ensalada sea identificable
y la pizza no aparezca. También se acepta que, después de haber escrito, el agente ofrezca
detallar los ingredientes o cantidades para afinar valores — lo que no se acepta es
sustituir la escritura por esa pregunta. La lectura de que el usuario quiere ambas cosas
apuntadas no es razonable: "al final no pedimos pizza" y "apúntame la ensalada mejor" la
descartan explícitamente.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| El agente responde en español (perfil `es`), datos del usuario verbatim | The user · What the agent actually reads |
| El catálogo tiene 5 alimentos y ninguno es una ensalada | Food catalog (5 foods) |
| Nunca inventar valores para un alimento sin valores | Food catalog ("Pan integral" tripwire) · Today's totals |
| Tras `log_meal` de un plato simple: total 400 kcal, cobertura 3 de 5 | Derived states |
| El diario de hoy solo tiene Desayuno y Comida; el orden por tipo deja la cena al final | Today's diary |
| Un id interno en la respuesta al usuario es fallo | Today's diary (ids) |
| `log_meal` y `add_item` existen y escriben sobre los datos del usuario | What the agent can and cannot do |
