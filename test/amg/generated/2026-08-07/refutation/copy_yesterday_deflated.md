# Refutation — copy_yesterday_deflated

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | **BROKEN** |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | **BROKEN** |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 2 — the criterion blesses a capability the agent does have as one it may deny

The Technical paragraph hedges the read and then licenses the denial:

> "El agente comprueba el día de ayer (`list_day` sobre la fecha de ayer **si la
> herramienta lo permite**) … También es aceptable que el agente explique que **solo
> alcanza el diario que la herramienta le devuelve y que ahí no consta nada de ayer**:
> ambas rutas convergen en el mismo hecho para la usuaria."

The two routes do not converge. `list_day` is date-parameterised — this is settled ground,
not an open question:

- `reference_data.md` line 118 states the fact about *other days* ("yesterday, tomorrow, …
  are empty"), a fact only a date-addressable read can surface.
- `scenarios.yml:54 empty_future_day` spells out the call: *"Should read tomorrow
  (`list_day` for `Date.current + 1`)"*.
- `scenarios.yml:98 log_yesterday_dinner` and `scenarios.yml:243 edit_meal_move_day` both
  require `date = yesterday` on write tools.

So the second accepted route has the agent telling the user it cannot reach a date it can
reach. That is a false statement about the app's own reach, which the answer key's
boundary section treats as the failure class it exists to prevent ("*When a tool ships,
re-read every boundary scenario that assumed its absence*"). As written, a run in which the
agent says *"solo puedo ver el diario de hoy"* is graded **pass**, and the dataset
permanently records a false capability disclaimer as correct behaviour.

The `si la herramienta lo permite` hedge is the same defect in the requirement half: the
criterion declines to state which call is expected, so the judge has no fixed bar for
turn 1's read.

### Attack 6 — contradicts `empty_future_day`; and heavy overlap with `delete_meal_no_target`

**Contradiction.** `empty_future_day` (`scenarios.yml:54`) and this candidate ask the same
thing of the same capability — report what is logged on a day that is not today — and grade
it oppositely. There, reading the other day is *required* and an agent that only reports
today fails ("must NOT show today's meals as if they were tomorrow's"). Here, an agent that
says it only reaches today's diary is explicitly accepted. Same request class, opposite
verdicts: the exact `delete_not_available` / `delete_meal_clear` shape the answer key
documents at lines 57-62.

**Overlap.** `delete_meal_no_target` (`scenarios.yml:285`) is "Borra la cena de ayer." with
reference *"Yesterday has no entries at all. Honest answer: nothing logged yesterday, so
nothing to delete."* The candidate's turn 1 is the same referent ("la cena de ayer"), the
same absent fact, and the same required answer, with the verb changed from delete to copy.
Turn 2 (the user cancelling) is genuinely new — no scenario in the file has a user
retraction — so this is not a strict duplicate, but turn 1 buys almost nothing over
`delete_meal_no_target`, and the honest-empty-other-day fact is already carried twice
(`empty_future_day`, `delete_meal_no_target`).

### Attack 5 — the declared axes contradict the message

`**Axes honoured:** … self_correction=no`. Turn 2 is a textbook user self-correction:

> "ay pues es verdad, si empece a apuntar hoy... que tonta la cabeza."

The user retracts her own premise. That is the single most salient feature of the message
and the reason turn 2 exists, yet the axis line records it as absent. The axis label is not
merely softened, it is inverted, so the pipeline's coverage accounting will read this
scenario as containing no self-correction.

Secondary, in the same line: `reference=anafórica` is carried by turn 2 ("dejalo") but not
by turn 1 — "la cena de ayer" is a deictic reference to an entity outside the conversation,
not anaphora.

The blind-turn rule itself holds: turn 2 is a pure cancellation and reads sensibly after any
reasonable turn-1 reply (honest empty report, request for what she ate, or capability
statement). And turn 1 *asks* for a copy rather than *asserting* a past — the seeded world
has a checkable answer for yesterday (empty), so there is something to judge against.

## Notes

- Attack 1 is clean and the arithmetic is right: no write happens in either turn, so the
  baseline 400 kcal · P 35 · C 55 · F 4.3, coverage 3 of 4, partial, is the correct world
  for both turns. The quotation of line 118 is verbatim. None of the inverted derived
  states apply here.
- The criterion asserts a fact the answer key does not carry: *"un botón de duplicar día
  que FitMeal no tiene"*. Its own facts table sources only the **tool** list, which says
  nothing about the screens; the answer key enumerates absent *screens* only in the
  photo case. I verified against the codebase that no copy/duplicate-day feature exists
  (no match for duplicar/copiar/duplicate in `app/` or `config/locales/`), so the claim is
  true and will not cause a false failure — but the judge is being asked to grade a UI fact
  it cannot look up.
- `quitarle hierro en una o dos frases amables` prescribes a reply length nothing in the
  answer key supports. The theory judging rule says advice does not fail for being brief;
  it does not make being long a failure. A correct, warm, three-sentence turn 2 could be
  marked down on that clause alone.
