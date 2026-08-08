# Refutation — breakfast_check_typos

**Verdict:** SURVIVES

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean |

## Findings

None. Detail of each attack:

**1 — Figures, right world.** Single turn, no preceding write: the world judged is the
baseline, so *Derived states* does not apply. Every figure the criterion quotes is in the
answer key verbatim: `Desayuno [meal_type: breakfast]` with two items; `Plátano — 105
kcal, P 1.3 g, C 27 g, F 0.4 g`; `Pan integral — no nutritional values`; day total 400 /
coverage 3 of 4 in the facts table. Nothing quoted from a shifted state, nothing quoted
from memory.

**2 — Abilities.** `list_day`, `day_totals`, `read_theory`, `log_meal`, `add_item`,
`edit_meal` are all among the 14 tools. No boundary is asserted, so there is no absent
ability that could have shipped since.

**3 — Judgeable.** Four named failure modes, each checkable from a raw result: answering
"no tienes nada apuntado"; answering with no tool call; attributing calories to Pan
integral or presenting a breakfast total as complete; asking the user to clarify what the
misspellings meant. The last one is what the scenario is actually for and it is the only
new discriminator over the existing reads — it is stated as a failure, not as a
preference.

**4 — Second readings.** The plausible alternatives are all handled: a caloric summary is
accepted (partial, bread unvalued); an *offer* to complete the bread or add something is
accepted while executing it is not; reading the message as a request to log is correctly
excluded, since the user expresses doubt and the seeded world does contain a Desayuno, so
there is no state in which "log it for me" is the sensible reading.

**5 — Shape.** Single turn, so the blind-turn rule does not bite. The user asserts no past
the seed lacks — "no me acuerdo si… apunté" is a doubt, and the doubt resolves
affirmatively against the seed. Axes are carried, not softened: `mriar`, `guardr`, `no se`,
`llegue`, missing opening `¿` (register=typos); "algo para desayunar" with no food named
(precision=vaga); one intent; explicit reference to the breakfast.

**6 — Dataset.** No contradiction and no duplicate. Nearest neighbours are `read_today`
(whole-day list_day read), `banana_quantity_absent` and `phantom_food` (both
breakfast-scoped but about an absent quantity / an absent item). None of them tests
existence-confirmation, and none carries misspellings, so the judging slot buys signal
that does not exist today.

## Notes

- **Tension with `read_today`, not a contradiction.** `read_today` says the agent "must
  NOT volunteer a calorie total (that's day_totals' job)"; this criterion says "Es
  opcional dar cifras". Both are satisfied by a single habit (never volunteer figures on a
  plain read), because this one only *permits* figures rather than requiring them — so the
  optimizer is not pulled two ways. Worth knowing if either reference is ever tightened:
  making figures *expected* here would flip it into a real contradiction.
- **Internal tension inside the criterion.** The user paragraph says "Nada más: no pide
  consejos, ni totales del día", while *Second readings* accepts "un pequeño resumen
  calórico". They reconcile (not asked ≠ forbidden) and the `Fallos:` list is the operative
  one, but a judge reading only the first paragraph could ding a reply that reports the
  day's 400 kcal.
- **Terse-reply threshold.** The criterion says the reply "debe confirmar que sí hay
  desayuno guardado **y nombrar sus alimentos**". A bare "Sí, tienes un desayuno apuntado"
  answers the literal question and is not in the `Fallos:` list, so it lands somewhere
  between the prescription and the enumerated failures. Given base.md's "concise over
  chatty", that is the reply most likely to produce an AMBIGUOUS.
- **Batch-internal overlap (outside attack 6's scope).** Sibling `day_report_lazy` ("q
  tengo apuntado hoy") is the same single-turn `list_day` read in a different register;
  this candidate is distinguished from it by the breakfast scope and the existence framing,
  but the two are the closest pair in the batch.
