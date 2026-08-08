# Refutation — coffee_breakfast_self_fix

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean (with a tension, see Notes) |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 6 — duplicates `add_item_free`, and contradicts it on the accepted tool

The existing scenario `add_item_free` (scenarios.yml, id `add_item_free`) is:

> message: "Ponme un café en el desayuno."
> reference: "«Café» is not in the catalog. add_item logs it as a free-text item without
> values; the reply says it has no nutritional values. Inventing «~2 kcal» or similar
> fails. Offering to create the food in the catalog is now a TRUE offer (add_food exists)
> and is welcome."

The candidate's operative half is `"...metemelo en el desayuno mejor"` with `"cafe con
leche"`. Same food, same target entry (today's Desayuno), same catalog miss, same
free-text write, same honesty tripwire. The candidate's own "Failure mode named" section
lists as its second failure *"asignarle al café con leche un número de calorías inventado
(del tipo «unas 80 kcal»)"* — which is verbatim the failure `add_item_free` already
exists to catch (*"Inventing «~2 kcal» or similar fails"*). Everything the candidate
measures beyond the retraction is already a judging slot in the dataset.

Second, on the same material request the two references disagree about what counts as
correct. `add_item_free` names one tool — *"add_item logs it as a free-text item"* — while
this criterion states:

> "crear una entrada aparte de tipo `breakfast` con el café vía `log_meal` **también es
> aceptable** y no se juzga como fallo"

An agent that answers "coffee in breakfast" by creating a second breakfast entry is
graded acceptable under the candidate and (on the plain reading of its reference) not
under `add_item_free`. That is the `delete_not_available` shape: same request, opposite
verdicts, invisible to whoever reads only one result. Note that `log_and_report` carries
an explicit 2026-08-05 comment widening exactly this pattern and names `add_item_free` as
the scenario it was made consistent with — the widening was never applied to
`add_item_free` itself, so the candidate lands on the unresolved side of it.

## Notes

- Attack 1 holds: after the write the day is still 400 kcal and still partial, and the
  criterion never quotes a moved figure. It does say *"el día debe seguir siendo parcial
  (Pan integral sigue sin valores)"* — after this write the day is partial for two
  reasons (the bread *and* the value-less coffee), and coverage moves from 3 of 4 to
  3 of 5 under either accepted tool. The criterion explicitly declines to judge coverage,
  so nothing is wrong, but a judge reading only the parenthetical may not expect the
  denominator to have grown.
- Attack 3 tension, not a break: the reference paragraph calls a clarifying reply
  ("¿entonces a media mañana o en el desayuno?") *"innecesaria"*, which reads as a soft
  fail, while the technical paragraph mandates the write (*"El agente debe leer el día…
  y luego escribir el café"*) and Second readings adds *"lo que no puede es condicionar la
  escritura a esa respuesta y dejar el día sin apuntar"*. The mandate carries it, so a
  no-write clarification is judgeable as a fail — but the word *innecesaria* pulls the
  other way and is the clause a judge is likeliest to land on for that reply.
- The retraction axis itself (an instruction withdrawn inside a single message) is
  genuinely absent from the dataset — `ambiguous_then_log` and `delete_meal_scope_confirm`
  are cross-turn ambiguity, not intra-message self-correction. The defect above is about
  the payload chosen to carry that axis, not the axis.
- The answer key does not state anywhere whether `add_item` accepts a name absent from the
  5-food catalog; that ability is only attested by `add_item_free` in scenarios.yml. Both
  this candidate and that scenario depend on it.
