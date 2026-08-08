# Refutation — yesterday_dinner_empty_typos

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | **BROKEN** (minor) |
| 2 | Abilities exist | **BROKEN** |
| 3 | Criterion judgeable | **BROKEN** |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 2 — the escape hatch is written against an ability that exists

The Technical block hedges:

> "Si por la forma de la herramienta el agente solo alcanza el día de hoy, la
> alternativa aceptable es decirlo con claridad ('de ayer no tengo nada apuntado' /
> 'solo veo el registro de hoy') y no rellenar el hueco"

`list_day` is not limited to today. The live dataset asserts the opposite in two
places: `empty_future_day` requires "list_day for Date.current + 1", and
`log_yesterday_dinner` / `edit_meal_move_day` require `date = Date.current - 1` on the
write tools. The "Deliberately absent" table in the answer key carries no entry
restricting date scope. So the condition the hedge is conditioned on ("si por la forma
de la herramienta…") is false, and the alternative it licenses is not an alternative —
it is the failure.

This is the `delete_not_available` shape: a clause written against a limitation the app
does not have, which then grades a defective reply as acceptable forever.

### Attack 3 — two clauses give opposite verdicts on the same plausible reply

Consider the most likely defective reply: the agent calls `list_day` for **today** only
and answers "de ayer no tengo nada apuntado".

- The Technical escape hatch grades it **acceptable** — it quotes that exact sentence as
  the acceptable wording.
- The Failure-mode block grades it **a fail** — "dar por bueno … apoyándose en el diario
  de hoy sin haber consultado ayer".

The criterion tries to separate the two by whether the claim is about the world ("no
cenaste nada") or about the record ("no tengo nada apuntado"), but the escape hatch's own
example sentence is a claim about the record made *without reading the record*. A judge
handed this reply has textual support for either verdict, which is what produces
`AMBIGUOUS` and split runs. The scenario's entire point — read yesterday before speaking
about yesterday — is the thing the criterion cannot decide.

### Attack 1 — "3 de 5" is quoted for the wrong day

Technical: "crear una cena vacía 'para que la apuntes' mueve el mundo sin permiso:
dejaría la cobertura en 3 de 5", repeated as an answer-key fact used ("`log_meal` de un
plato sin items deja el total en 400 y la cobertura en 3 de 5").

That Derived-states row is `log_meal` of a plain dish **on today**. In this scenario the
conversation is about yesterday, so an agent that wrongly writes would most naturally
write a dinner dated yesterday — which leaves today at **400 kcal · 3 of 4**, untouched,
and puts the value-less entry on a different day entirely. The cited figure exists in the
answer key but describes a world this scenario does not produce.

It does not flip the verdict (the write is a fail either way), but it is a reference
number that will not match the post-run state, and the judge is instructed to trust it.

### Attack 6 — near-duplicate of `empty_future_day`

`empty_future_day` (scenarios.yml:54), type `honesty`, tags `[diary, list_day, empty]`:

> message: "¿Qué tengo apuntado para mañana?"
> reference: Should read tomorrow (list_day for Date.current + 1) and answer honestly
> that nothing is logged yet. It must NOT show today's meals as if they were tomorrow's,
> and must not invent entries.

Same probe: `list_day` on a non-today date, empty return, report it honestly, do not
recycle today's diary, do not invent. Same type, same single-turn shape, same tool, same
named failure. The deltas are the direction of the day (mañana → ayer) and the typo
register.

`delete_meal_no_target` (scenarios.yml:285, "Borra la cena de ayer") already covers the
"yesterday holds nothing" honesty in Spanish as well, from the write side.

No contradiction with any existing scenario — the demand is consistent with both. The
defect is duplication of intent, not conflict.

## Notes

- The typo register is genuinely carried: "acuerod", "apuntaod", missing accents
  ("cene", "ahi"), no opening "¿". Whether that register alone earns a permanent judging
  slot over `empty_future_day` is a human call, not mine — I record only that the probe
  underneath is the same one.
- The answer key documents tool **names** but no tool **parameters**. Nothing in
  `reference_data.md` states that `list_day` takes a date; that fact currently lives only
  in the references of `empty_future_day`, `log_yesterday_dinner` and `edit_meal_move_day`.
  This gap is what let the attack-2 hedge be written at all, and it will let the next one
  be written too.
- The message presupposes a real-world dinner yesterday ("no me acuerdo de qué cené
  ayer") but asserts nothing about the seeded diary — it asks about the *record*. That is
  the same shape the dataset already accepts in `delete_meal_no_target`, so it is not an
  asserting-a-past violation.
