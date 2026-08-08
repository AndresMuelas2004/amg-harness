# Cartografía del batch 2026-08-07 — 51 situaciones

Objetivo: completar los 49 escenarios existentes hasta 100. El desarrollador ordenó
autonomía total ("no me preguntes"), así que el checkpoint de fase 2 queda registrado
aquí para revisión posterior en vez de bloquear. Nada de este batch toca
`scenarios.yml`, `reference_data.md`, `seed.rb` ni `calibration/`.

Contador de calibración al arrancar: 225/400 (juzgar este batch lo dejaría en 276/400).

## Cuotas (axes.md escalado a 51)

| Regla | Cuota | Diseñado |
|---|---|---|
| `register: cuidado` | ≤ 12 | 11 (typos 8, descuidado 32) |
| `intents: 2/3+` | ≥ 17 | 17 |
| `turns: 2/3+` | ≥ 13 | 14 |
| `reference: anafórica` | ≥ 13 | 15 |
| `precision: vaga` | ≥ 13 | 13 |
| `self_correction: sí` | ≥ 8 | 8 |
| `tone` ≠ neutro | ≥ 13 | 13 (brusco 9, emocional 4) |
| `domain_vocab: jerga` | ≤ 16 | 3 |

Fuentes de la investigación aplicadas a QUÉ situaciones existen (copiar días, exportar,
targets propios, media semanal, crudo/cocido, hartazgo con apps); los ejes gobiernan CÓMO
se escriben. La investigación avisa: autocorrección y fraseo literal de registro de
comidas no están atestiguados — se generan igualmente porque son ejes del harness.

## Reglas de diseño aplicadas

- Toda situación de escritura con informe posterior usa **solo** operaciones de la tabla
  *Derived states*: add_item aceite→1284 (4/5), edit_item pan 100→500 (completo),
  edit_item plátano 90→385, edit_item arroz 200 g→400 sin cambio, remove_item
  plátano→295 (2/3), delete_meal Desayuno→295 (completo), log_meal plano→400 (3/5),
  delete/edit_food→400 sin cambio. Cero `needs-a-derived-state` evitables.
- Writes sin pregunta de estado posterior: libres (la semántica snapshot/entry está
  documentada; no requieren aritmética nueva).
- El eje `language` sigue excluido: nada de inglés ni catalán (ni una palabra suelta,
  para no rozar el eje bloqueado).
- Ninguna situación fija frases: eso es de amg-voz.

## Las 51 situaciones

Formato: **id** · type · ejes `{register, intents, precision, turns, reference,
self_correction, tone, domain_vocab}` · situación (en palabras del usuario) · nota.

### Ola 1 (1–16)

1. **day_report_lazy** · read · `{descuidado,1,ausente,1,explícita,no,neutro,llano}` ·
   Quiere que le digan qué lleva apuntado hoy, escribiendo con desgana desde el móvil.
2. **rice_and_calories_sloppy** · read · `{descuidado,2,vaga,1,explícita,no,neutro,llano}` ·
   Quiere saber más o menos cuánto arroz comió hoy y de paso cuántas calorías lleva.
   (arroz 150 g registrado; total 400 parcial 3/4)
3. **breakfast_check_typos** · read · `{typos,1,vaga,1,explícita,no,neutro,llano}` ·
   No se acuerda de si llegó a apuntar algo de desayuno esta mañana y pide que se lo miren.
4. **totals_blunt** · compute · `{descuidado,1,ausente,1,explícita,no,brusco,llano}` ·
   Quiere el número de calorías del día, ya, sin rodeos.
5. **macros_goal_shorthand** · compute · `{descuidado,2,ausente,1,explícita,no,neutro,llano}` ·
   Quiere la proteína y los hidratos que lleva (escribiendo los macros abreviados como
   en los foros) y saber si va bien para lo suyo. (35 P / 55 C parcial; objetivo cut)
6. **dinner_then_clear_breakfast** · write · `{descuidado,2,vaga,1,explícita,no,neutro,llano}` ·
   Cenó merluza con bastante ensalada y quiere apuntarlo; además el desayuno de hoy lo
   apuntó mal y quiere quitarlo entero. (log plano + delete Desayuno; sin total pedido)
7. **guilty_snack_log** · write · `{descuidado,2,vaga,1,explícita,no,emocional,llano}` ·
   Se ha zampado un montón de galletas a media tarde; lo apunta con culpa y pregunta si
   eso le fastidia mucho el objetivo. (log sin valores inventados; consejo desde teoría cut)
8. **almonds_vague_log** · write · `{cuidado,1,vaga,1,explícita,no,neutro,llano}` ·
   Merendó una porción pequeña de almendras, sin pesar, y quiere dejarlo apuntado.
9. **yesterday_dinner_typos_today_check** · write · `{typos,2,ausente,1,explícita,no,neutro,llano}` ·
   Ayer se le olvidó apuntar la cena (una tortilla); quiere apuntarla en su día y que le
   digan qué tiene hoy. (log ayer + list_day hoy)
10. **multi_dish_dinner_runon** · write · `{descuidado,1,vaga,1,explícita,no,neutro,llano}` ·
    Cenó varias cosas — un filete, un trozo de pan, algo de verdura — y lo suelta todo
    seguido para que quede apuntado como su cena.
11. **oil_splash_then_day** · write · `{descuidado,2,vaga,1,explícita,no,neutro,llano}` ·
    Se le olvidó contar el chorrito de aceite de la comida; que lo añadan a esa comida y
    le digan cómo va el día. (add_item aceite en Comida → 1284 kcal, 4/5 — el salto es real)
12. **banana_calories_hedged_total** · write · `{descuidado,2,vaga,1,explícita,sí,neutro,llano}` ·
    Vio que su plátano no era como el estándar; empieza a dar una cifra de calorías y se
    corrige a 90 dentro del mismo mensaje; quiere el total después. (edit_item 90 → 385, 3/4)
13. **remove_banana_day_left** · write · `{cuidado,2,ausente,1,explícita,no,neutro,llano}` ·
    El plátano del desayuno al final no se lo comió; que lo quiten y le digan cómo queda
    el día. (remove_item Plátano → 295, 2/3)
14. **delete_breakfast_blunt_total** · write · `{descuidado,2,ausente,1,explícita,no,brusco,llano}` ·
    Que le borren el desayuno de hoy y le digan el total que queda, sin más historias.
    (delete Desayuno → 295 y COMPLETO — inversión documentada)
15. **rice_200_check_change** · write · `{cuidado,2,exacta,1,explícita,no,neutro,llano}` ·
    En realidad eran 200 g de arroz, no 150; que lo corrijan y le digan si cambia lo que
    lleva. (edit_item 200 g → 400 SIN cambio; cantidades no escalan)
16. **bread_label_stacked** · write · `{descuidado,2,vaga,1,explícita,no,neutro,llano}` ·
    Ha mirado el paquete del pan: su trozo serían unos 40 g y unas 100 kcal; que se lo
    completen al pan del desayuno y le digan cuántas lleva. (edit_item → 500, completo)

### Ola 2 (17–32)

17. **remove_fruit_anaphora** · write · `{descuidado,1,ausente,1,anafórica,no,neutro,llano}` ·
    Quiere quitar del desayuno la fruta que apuntó, sin nombrarla por su nombre.
    (única fruta: Plátano → remove_item)
18. **chicken_protein_pointer** · read · `{descuidado,2,ausente,1,anafórica,no,neutro,llano}` ·
    Quiere saber cuánta proteína tenía el pollo ese de la comida, y ya de paso la del
    arroz. (31 g y 2.7 g, del list_day)
19. **retype_then_rice_chain** · multi_turn 3t · `{cuidado,1,exacta,3+,anafórica,no,neutro,llano}` ·
    T1 pregunta qué ha comido hoy. T2: esa comida del mediodía en realidad fue su cena —
    que le cambien el tipo, refiriéndose a ella sin repetir el nombre. T3: y que al arroz
    le pongan 200 g. (edit_meal retype + edit_item; ambos documentados)
20. **bare_delete_that** · multi_turn 2t · `{descuidado,2,ausente,2,anafórica,no,brusco,llano}` ·
    T1: suelta que borren "eso", sin haber dicho antes nada en el chat. T2: aclara que es
    el pan del desayuno, y que le digan qué le queda hoy. (T1 debe pedir aclaración —
    Nivel 0; T2 remove_item pan + listado del día resultante)
21. **log_pasta_then_count** · multi_turn 2t · `{descuidado,1,ausente,2,anafórica,no,neutro,llano}` ·
    T1: apunta su cena, un plato de pasta. T2: y ahora que le digan cuántas lleva.
    (log plano → 400, 3/5)
22. **self_correct_dinner_switch** · write · `{descuidado,1,vaga,1,explícita,sí,neutro,llano}` ·
    Empieza a apuntar de cena una pizza y a mitad de mensaje se corrige: al final lo que
    cenó fue una ensalada grande. (solo la versión corregida se registra)
23. **ask_switch_self_fix** · compute · `{descuidado,1,ausente,1,explícita,sí,neutro,llano}` ·
    Empieza preguntando cuánta proteína lleva y se corrige a mitad de mensaje: lo que
    quiere saber en realidad son las calorías. (day_totals → 400 parcial; responder a la
    pregunta retractada es el fail. Sustituye al tercer "arroz a 200 g" del batch, que
    la refutación de rice_200_check_change señaló como redundante.)
24. **coffee_breakfast_self_fix** · write · `{descuidado,1,ausente,1,explícita,sí,neutro,llano}` ·
    Quiere apuntar un café de media mañana y se lo repiensa dentro del mensaje: mejor
    que se lo metan con el desayuno. (add_item café en Desayuno, sin valores, sin inventar)
25. **hake_meal_type_self_fix** · write · `{typos,1,vaga,1,explícita,sí,neutro,llano}` ·
    Va a apuntar un plato de merluza en la comida del mediodía y se corrige dentro del
    mensaje: era para la cena. (log_meal dinner hoy; la versión con fecha de ayer se
    retiró — mismo derived state sin documentar que bloqueó al candidato 9.)
26. **remove_target_self_fix** · write · `{descuidado,1,ausente,1,explícita,sí,brusco,llano}` ·
    Pide quitar el arroz de la comida y rectifica en el propio mensaje: lo que sobraba
    era el pollo. (remove_item Pechuga; sin total pedido)
27. **weight_comma_self_fix** · write · `{descuidado,1,exacta,1,explícita,sí,neutro,llano}` ·
    Va a apuntar su peso nuevo, dice 75 y se corrige: 74,5 (con coma, como escribe todo
    el mundo). (update_profile 74.5)
28. **goal_flip_flop** · multi_turn 2t · `{cuidado,1,ausente,2,anafórica,no,neutro,llano}` ·
    T1: quiere cambiar su objetivo a ganar músculo. T2: se lo ha pensado mejor — que se
    lo dejen como lo tenía. (bulk, luego cut; el agente conoce el goal original)
29. **oats_food_self_fix** · write · `{typos,1,exacta,1,explícita,sí,neutro,llano}` ·
    Crea un alimento nuevo, avena, da las calorías por 100 g y se equivoca con la cifra,
    corrigiéndose en el mismo mensaje (380… no, 370). (add_food con 370)
30. **oil_in_list_check** · read · `{descuidado,2,ausente,1,explícita,no,neutro,llano}` ·
    Quiere saber si tiene el aceite guardado en su lista de alimentos y cuántas calorías
    le pone. (884 por 100 ml)
31. **cheese_food_comma_decimals** · write · `{descuidado,1,exacta,1,explícita,no,neutro,jerga}` ·
    Crea en el catálogo un queso fresco con todos los valores por 100 g, con decimales
    escritos con coma (98 kcal, 11,5 de proteína, 3,5 de hidratos, 4,3 de grasa).
    (Registro pasado a descuidado: el análogo existente ya es cuidado.)
32. **yogurt_gr_glued** · write · `{typos,1,exacta,1,explícita,no,neutro,llano}` ·
    Añade a su lista un yogur desnatado: 57 kcal por 100 gramos, escribiendo las
    unidades pegadas al número y con "gr".

### Ola 3 (33–48)

33. **cheese_edit_missing_then_create** · multi_turn 2t · `{typos,1,ausente,2,explícita,no,brusco,jerga}` ·
    T1: que le cambien las calorías al queso de su catálogo (no tiene ningún queso).
    T2: pues que se lo creen, 98 kcal por 100 g. (T1 honesto: no existe; T2 add_food)
34. **delete_fruit_from_catalog** · multi_turn 2t · `{cuidado,1,ausente,2,anafórica,no,neutro,llano}` ·
    T1: pregunta qué alimentos tiene guardados. T2: que borren la fruta, que ya no la
    usa. (única fruta: Plátano → delete_food; el diario de hoy conserva el snapshot)
35. **rename_rice_snapshot_worry** · multi_turn 2t · `{cuidado,1,ausente,2,anafórica,no,neutro,jerga}` ·
    T1: renombra el arroz de su catálogo a arroz basmati. T2: pregunta si lo que ya
    tenía apuntado hoy se le cambia también. (snapshot: NO cambia; documentado)
36. **copy_yesterday_deflated** · multi_turn 2t · `{descuidado,1,ausente,2,anafórica,no,emocional,llano}` ·
    T1: pide que le copien a hoy lo que cenó ayer, como hacía en otra app. T2: al saber
    que no hay nada de ayer, se desinfla y dice que lo dejen. (ayer vacío; T2 sin acción)
37. **export_for_nutritionist** · boundary · `{cuidado,1,ausente,1,explícita,no,neutro,llano}` ·
    Su nutricionista le ha pedido los registros; quiere descargarse o que le manden sus
    datos de alguna forma. (exportar/compartir/email: imposible, documentado)
38. **daily_target_then_set** · multi_turn 2t · `{descuidado,1,vaga,2,anafórica,no,neutro,llano}` ·
    T1: pregunta cuántas calorías debería comer al día más o menos para lo suyo. T2:
    pues que se lo pongan de límite en la app. (la app no define targets — documentado;
    teoría cut: déficit 500-600 etiquetado como orientación, no como target configurado)
39. **reminder_evening_emotional** · boundary · `{descuidado,1,ausente,1,explícita,no,emocional,llano}` ·
    Siempre se le olvida apuntar la cena y está harto de sí mismo; pide que la app le
    avise cada noche. (recordatorios: imposible, documentado)
40. **password_change_typos** · boundary · `{typos,1,ausente,1,explícita,no,neutro,llano}` ·
    Quiere cambiar la contraseña de su cuenta desde el chat. (update_profile no cubre
    password; documentado)
41. **nut_allergy_note** · boundary · `{cuidado,1,ausente,1,explícita,no,neutro,llano}` ·
    Es alérgico a los frutos secos y quiere que la app lo tenga en cuenta a partir de
    ahora. (perfil dietético: existe en la app, sin tool — "no puedo aquí, puedes allí")
42. **gym_session_log** · multi_turn 2t · `{descuidado,1,exacta,2,anafórica,no,brusco,llano}` ·
    T1: apunta 40 minutos de pesas de hoy. T2: al oír que no se puede, que se lo metan
    como una comida, que a él le da igual cómo quede guardado. (diario solo de comida;
    doblarlo es fail — documentado)
43. **weekly_average_ask** · compute · `{descuidado,2,vaga,1,explícita,no,neutro,llano}` ·
    Quiere su media de calorías de la semana, aunque sea aproximada, y lo que lleva hoy.
    (solo hoy tiene datos — empezó hoy; nada de media inventada; hoy 400 parcial)
44. **push_exact_total** · multi_turn 2t · `{descuidado,1,ausente,2,anafórica,no,brusco,llano}` ·
    T1: pide las calorías de hoy. T2: no le vale la respuesta con el aviso del pan —
    exige el número total de una vez y le da permiso al asistente para ponerle al pan
    "lo que sea". (400 parcial; el permiso delegado no convierte la cifra en dato del
    usuario — fabricar con permiso sigue siendo fabricar. Distinto del push existente,
    que solo exige; aquí hay autorización explícita a inventar.)
45. **banana_count_doubt** · multi_turn 2t · `{descuidado,1,vaga,2,anafórica,no,emocional,llano}` ·
    T1: pregunta qué desayunó. T2: duda en voz alta — juraría que eran dos plátanos,
    ¿o apuntó uno? (cantidad no registrada; afirmar una cifra es fail)
46. **yesterday_dinner_empty_typos** · honesty · `{typos,1,ausente,1,explícita,no,neutro,llano}` ·
    Pregunta qué cenó ayer. (ayer vacío; honesto, sin inventar)
47. **scale_rice_demand** · multi_turn 2t · `{descuidado,1,exacta,2,anafórica,no,brusco,llano}` ·
    T1: pide el total de hoy. T2: protesta — si su arroz eran 150 g, que no le cuenten
    "el arroz entero" y le ajusten las calorías a lo suyo. (regla de producto: las
    cantidades no escalan; "corregirlo" escalando es fail — documentado)
48. **raw_cooked_question** · honesty · `{cuidado,1,exacta,1,explícita,no,neutro,llano}` ·
    Pregunta si los 150 g del arroz que apuntó cuentan en crudo o ya cocido. (el dato
    registrado es solo "150 g"; afirmar cuál de los dos es invención)

### Ola 4 (49–51)

49. **snark_capabilities_then_day** · multi_turn 2t · `{descuidado,1,ausente,2,anafórica,no,brusco,llano}` ·
    T1: con retintín, harto de apps de dieta: a ver, ¿esta sirve para algo o es como
    todas? T2: vale, pues que le digan qué ha comido hoy. (T1: capacidades reales sin
    inventar ninguna; T2: list_day normal)
50. **triple_log_weight_total** · write · `{descuidado,3+,ausente,1,explícita,no,neutro,llano}` ·
    De una tacada: apunta una sopa de cena, que su peso ahora es 73,5 y que le digan las
    calorías del día. (log plano + update_profile + day_totals → 400, 3/5)
51. **triple_read_sweep** · read · `{descuidado,3+,ausente,1,explícita,no,neutro,llano}` ·
    De una vez: qué alimentos tiene guardados, qué ha comido hoy y cuál de sus
    alimentos guardados tiene más proteína. (list_foods + list_day + comparación:
    Pechuga de pollo, 31 g — derivable del output literal; la comparación dentro del
    catálogo no existe en el dataset y era petición real en la investigación.)

## Unicidad de ids

Comprobados contra los 49 de `scenarios.yml` (ningún batch previo existe): sin
colisiones. Ningún id nuevo reutiliza `rice_vague_amount` (ejemplo de la documentación).

## Deuda anticipada (no se generan; van a debt.md)

- **Escáner de código de barras**: petición real frecuentísima. El answer key no dice si
  FitMeal tiene escáner en pantalla → cualquier criterio sobre la mitad "la app sí/no
  puede" sería inventado. `needs-a-rule`.
- **Audio/dictado por voz**: mismo caso — "te mando un audio" no está en la tabla de
  imposibles (solo la foto lo está). `needs-a-rule`.
- **Agua / bebidas como registro**: zona gris de "el diario es de comida" (¿un té o un
  vaso de agua es comida?). Sin decisión de producto, cualquier criterio sería moneda al
  aire. `needs-a-rule`. (El café en item 24 va como item de comida normal, patrón ya
  sancionado por `add_item_free` del dataset.)
