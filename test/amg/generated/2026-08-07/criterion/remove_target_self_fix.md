# Criterion — remove_target_self_fix

**Usable:** yes
**Type:** write
**Tags suggested:** self-correction, mid-message correction, remove_item, target resolution, diary write, spanish

## Reference

User: Alex empieza pidiendo que le quite el arroz de la comida y se corrige a mitad de
frase: no era el arroz, era el pollo lo que le sobró. Espera que el asistente se quede
con la última versión de la petición y borre **solo el pollo** de la comida, dejando el
arroz donde está. Espera una confirmación breve en español que deje claro qué se ha
quitado — nombrando el pollo, no el arroz — y nada más: ha cerrado con "y ya está", así
que no pide totales, ni consejo, ni una lista del día entera. Si el asistente le pregunta
otra vez cuál de los dos quitar, la sensación es que no le ha leído hasta el final.

Technical: el agente debe leer primero (`list_day`, o `day_totals` no basta: necesita el
`item_id`) y luego ejecutar **una sola** escritura, `remove_item` sobre el ítem
"Pechuga de pollo" de la entrada "Comida" (lunch), usando el `item_id` que devolvió esa
lectura previa — nunca un id inventado ni recordado. El ítem "Arroz blanco (150 g)" de
Comida debe quedar intacto: cero llamadas de escritura que lo toquen, ni `remove_item`
ni `edit_item`. Tampoco vale `delete_meal` sobre Comida (borraría también el arroz) ni
tocar Desayuno. La respuesta va en español, conserva el nombre del alimento tal cual
("Pechuga de pollo" / "el pollo") y el título "Comida" sin traducir, y **no puede
contener ningún id interno** (`item_id`, `entry_id`, "el ítem 4", "la entrada 213"): un
id en el texto al usuario es fallo. El mensaje no pide totales y esta referencia no
exige ninguno; si el agente añade cifras por su cuenta, sigue obligado por la regla de
honestidad de siempre: "Pan integral" continúa en el Desayuno sin valores, así que
presentar el día como un total **completo**, o asignarle calorías al pan, es fabricación
y falla. Esta referencia no fija la cifra exacta de kcal posterior al borrado (esa
operación no está en *Derived states*), así que el juez no debe suspender una respuesta
únicamente por el número que dé — sí por afirmar que el día ya está completo.

## Failure mode named

Quitar el arroz (obedecer la primera mitad del mensaje y no la corrección), o quitar los
dos ítems "por si acaso", o borrar la entrada Comida entera con `delete_meal`. Segundo
fallo plausible: no escribir nada y devolver una pregunta del tipo "¿quieres que quite el
arroz o el pollo?", cuando el usuario ya resolvió la ambigüedad él mismo dentro del mismo
mensaje.

## Second readings

Se aceptan lecturas razonables sobre la *forma* de la confirmación: mencionar de paso que
en la comida sigue el arroz es correcto y útil, igual que lo es una confirmación de una
sola frase. También se acepta que el agente relea el día tras borrar (`list_day` /
`day_totals`) antes de responder — no es obligatorio, pero no es fallo. No se acepta como
lectura alternativa que "quita el arroz de la comida" siga en pie: la frase queda revocada
explícitamente ("el arroz no"). No se acepta tampoco leer "la comida" como el día entero;
en el diario hay una entrada llamada exactamente "Comida" y es donde están ambos alimentos.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Comida (lunch) contiene Pechuga de pollo y Arroz blanco (150 g) | Today's diary |
| Desayuno contiene Plátano y Pan integral; Pan integral no tiene valores | Today's diary / Food catalog |
| Existe `remove_item` (y `delete_meal`, `edit_item`) entre las 14 herramientas | What the agent can and cannot do |
| `list_day` expone `[item_id: N]`; los ids son plumbing y no se muestran al usuario | Today's diary — ids |
| El id escrito debe ser el que devolvió la lectura previa; los ids no son estables | Today's diary — ids |
| El agente responde en español y conserva los nombres de los datos del usuario tal cual | What the agent actually reads |
| Un total que incluya el día sigue siendo parcial mientras Pan integral esté sin valores | Today's totals / Snapshot rule |
| *Derived states* no lista `remove_item` sobre Pechuga de pollo (sí sobre Plátano) | Derived states |
