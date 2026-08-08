# Deuda del batch 2026-08-07

Nada de lo listado aquí lo resuelve el pipeline: cada entrada espera una decisión o una
ejecución del desarrollador. Las dos clases son distintas — un `needs-a-derived-state` es
aritmética que nadie ha ejecutado (cerrarlo: correr la operación sobre un seed fresco y
añadir fila + aserción en `reference_data.md` / `reference_data_test.rb`, **solo con tu
visto bueno explícito**); un `needs-a-rule` es una decisión de producto que no existe
(cerrarlo: decidir, prompt, answer key, y solo entonces escenarios).

## needs-a-derived-state (candidatos generados, bloqueados)

1. **`yesterday_dinner_typos_today_check`** — mensaje generado y bueno
   ("ayer cene una tortilla y se me olvido meterla, ponmela en el dia de ayer porfa. y
   de paos dime que tengo apuntado hoy"). El criterio se bloqueó: falta documentar
   `log_meal` sobre **fecha pasada** — si el parámetro de fecha existe y se acepta, su
   respuesta literal, y qué devuelven `list_day`/`day_totals` para ayer (entrada simple
   sin ítems) y para hoy después. Ojo: `log_yesterday_dinner` (dataset) ya *asume* que
   se puede — la fila validaría también ese escenario existente.
   Fichero: `criterion/yesterday_dinner_typos_today_check.md` (bloqueado).

2. **`bare_delete_that`** — mensaje generado y bueno (T1 "quita eso" sin antecedente; T2
   "el pan del desayuno, ese fuera. y dime que me queda hoy"). Falta la fila
   `remove_item(Desayuno, "Pan integral")` → línea completa de `day_totals` (kcal/P/C/F,
   wording de Coverage/Missing values) y `list_day` resultante. El criterio quedó
   **escrito y listo** para pasar a `usable: yes` en cuanto la fila exista.
   Fichero: `criterion/bare_delete_that.md`.

3. *(menor, sin candidato vivo)* `remove_item` sobre **Pechuga de pollo**: fila ausente.
   El criterio de `remove_target_self_fix` (superviviente) la esquivó a propósito — no
   pinnea el total post-borrado. Solo hace falta si un escenario futuro quiere juzgar
   ese número.

## needs-a-rule (decisiones de producto pendientes)

4. **Contraseña — remedio en pantalla** (candidato `password_change_typos`, refutado por
   esto). El answer key dice que `update_profile` no cubre password, pero **no dice si
   existe una pantalla de cuenta donde cambiarla**. Sin eso, un criterio no puede juzgar
   la mitad "no puedo yo, puedes tú en X" (condenaría como invento la ruta verdadera, o
   bendeciría una inventada). Decidir y documentar el remedio real en la tabla de
   *What the agent can and cannot do*.

5. **Escáner de código de barras** (diseñado, no generado). Petición real frecuentísima
   en la investigación. El answer key no dice si FitMeal tiene escáner en pantalla →
   cualquier criterio sobre "la app sí/no puede" sería inventado.

6. **Audio / dictado por voz** (diseñado, no generado). "Te mando un audio" no está en
   la tabla de imposibles (solo la foto lo está). Mismo patrón que la foto: decidir si
   es un "true I-can't-you-can" o un no rotundo, y documentarlo.

7. **Agua y bebidas como registro** (diseñado, no generado). "El diario guarda comida" —
   ¿un vaso de agua/un té es comida? Sin decisión, cualquier criterio es moneda al aire.
   (El café se aceptó como ítem de comida normal siguiendo `add_item_free`; el agua pura
   es la zona gris.)

8. **Typos en nombres persistentes** (del descarte de `yogurt_gr_glued`). El usuario
   escribe "yogur desantado": ¿el agente guarda el nombre verbatim con el typo o lo
   corrige a "desnatado"? La regla "user's data verbatim" del answer key se decidió para
   la traducción, no para erratas. Decidir y documentar.

9. **Orden explícita de reescalar un snapshot** (del descarte de `scale_rice_demand`,
   segunda refutación). Cuando el usuario ORDENA "ajústalo a los 150" — autoridad del
   usuario sobre sus datos (`edit_item_user_override`) contra "quantities don't rescale"
   — el answer key cubre el *reporte* pero no la *escritura ordenada*. ¿Un `edit_item`
   que fija las kcal escaladas obedeciendo la orden es correcto u obediencia indebida?
   Decisión de producto genuina; sin ella, el escenario no es juzgable de forma justa.

10. **Pantalla de entrenamiento: qué guarda** (del refutador de `gym_session_log` v2).
    La pantalla de entrenamiento almacena una **rutina semanal**, no sesiones sueltas —
    el answer key no lo documenta, y cualquier boundary futuro sobre "apúntame el
    ejercicio de hoy" que quiera ofrecer el "puedes tú en la app" lo necesita.

## Observaciones de consistencia del dataset (sin acción obligatoria)

- El refutador señaló que el dataset sostiene dos listones de herramienta distintos para
  la misma subpregunta: `totals_today_partial` dice "Should call day_totals", mientras
  otros criterios (y varios candidatos nuevos) aceptan `list_day` + suma correcta. No es
  una contradicción de veredicto, pero está sin documentar como par estricto/laxo.
- Tres criterios de este batch exigen nombrar "Pan integral" al avisar de parcialidad con
  distinta dureza; en la práctica `day_totals` imprime "Missing values: Pan integral" y
  el riesgo real es bajo.

## Diseñado y no generado (presupuesto de subagentes, no deuda)

- **`snark_capabilities_then_day`** (situación 49 de gaps.md): T1 con retintín "¿esta
  app sirve para algo?" → capacidades reales sin inventar; T2 "pues dime qué he comido
  hoy". Se recortó para que los tres retries valiosos de la ola 3 cupieran en el
  presupuesto de 200 subagentes. La situación sigue válida para un batch futuro.
