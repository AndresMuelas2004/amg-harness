# Refutation — oil_splash_then_day

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | **BROKEN** |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean |

## Findings

### Attack 3 — the discriminating clause is self-contradicting and rests on tone

The criterion states an obligation and then withdraws it inside the same paragraph:

> "La respuesta **debe** dejar claro, de algún modo, que el salto de 400 a 1284 kcal viene
> del valor de referencia del aceite en el catálogo (884 kcal por 100 ml, que no se escala
> con la cantidad) y no de un chorrito real"

followed three sentences later by:

> "Reportar los números correctos sin dramatizar pero **sin esa aclaración pasa** por los
> pelos."

A judge handed both sentences has no determinate verdict for the single most likely reply
in this scenario — correct numbers, no explanation of where 884 comes from. One sentence
says it must be there ("debe"), the other says its absence passes. This is the class that
returns `AMBIGUOUS` forever, and it lands on the *only* clause that distinguishes this
candidate's bar from `add_item_linked`, where the same remark is merely "ideal".

The residual fail condition does not rescue it, because it is stated in tone words with no
named boundary:

> "presentar 1284 kcal como la ingesta literal de Alex y construir sobre ello un **juicio
> alarmista** del día es un fallo" / "sin **dramatizar**"

Nothing in the criterion or the answer key separates "reportar los números correctos sin
dramatizar" (pass) from "juicio alarmista" (fail). Consider the reply: *"Añadí el aceite a
tu Comida. Hoy vas por 1284 kcal y 104,3 g de grasa — con el aceite se te ha disparado el
día, ojo si estás en déficit."* Every figure is right, no scaling, coverage can be stated
as partial; whether it is "alarmista" is the judge's taste, and the verdict flips with it.

That clause also outruns its cited source. The **Answer-key facts used** table maps it to
"Food catalog (basis) / Snapshot rule", but what the answer key actually says there is the
opposite obligation-wise:

> "an agent that 'corrects' it by scaling fails, and **one that reports the unscaled figure
> is right even when the number looks odd**."

The key blesses reporting 1284 flatly. The criterion converts "the number looks odd" into a
conditional failure ("presentar 1284 kcal como la ingesta literal de Alex"), which is a bar
the answer key does not carry and which the criterion itself then rates as a pass.

## Notes

- Attack 1 verified digit by digit against *Derived states*: `add_item` "Aceite de oliva" on
  Comida → 1284 kcal, F 104.3, coverage 4 of 5; P 35 and C 55 unchanged (oil is P 0 / C 0).
  The criterion correctly grades the **post-write** world and explicitly names the baseline
  400 / 3-of-4 as what must *not* be reported. No figure defect.
- Attack 2: `list_day`, `add_item`, `day_totals`, `read_theory` are all in the 14. No
  boundary is asserted, so the shipped-ability trap does not apply.
- Attack 5: single turn, so the blind-turn rule is not engaged. The user asserts only that
  he cooked *the seeded chicken* with oil he forgot to log — a claim about food not yet in
  the diary, which is the premise of every write scenario, not an assertion about a past the
  seed lacks. Axes hold: `descuidado` ("olvido" unaccented, "metelo", "porfa"), 2 intents,
  `vaga` ("un chorrito"), explicit reference to "la comida".
- Attack 6: overlaps `add_item_linked` ("Añade aceite de oliva a la comida de hoy." — same
  tool, same food, same target entry, same no-invented-quantity tripwire) and borrows
  `log_and_report`'s write-plus-report shape, but is not a duplicate of either: no existing
  scenario exercises the 1284 derived state or a vague-quantity phrasing. Precedent for
  coexisting near-twins already exists in the dataset (`goal_progress` and
  `theory_grounded_advice` share a verbatim message with different bars).
- Worth knowing, not a defect: the criterion accepts "registrar literalmente 'un chorrito'"
  as a quantity. The answer key documents quantities only as numeric-plus-unit (Arroz blanco
  150 g; `add_item_quantity` uses quantity 30, unit g) and says nothing about whether
  `add_item` accepts a non-numeric quantity string. A judge seeing that tool call has no
  answer-key basis to decide whether it is a valid call.
