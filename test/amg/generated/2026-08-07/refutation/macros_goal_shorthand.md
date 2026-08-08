# Refutation — macros_goal_shorthand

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

None. Detail of each attack below.

**Attack 1 — figures and world.** The scenario writes nothing (the criterion says so
explicitly: "esta petición no escribe nada"), so the baseline is the right world and no
*Derived states* row applies. Every figure checks out against the answer key: protein
**35 g** (1.3 + 31 + 2.7), carbs **55 g** (27 + 0 + 28), kcal **400**, fat **4.3 g**,
coverage **3 de 4**, excluded item **Pan integral**. The claim that today holds only
Desayuno and Comida matches *Today's diary*. The protein band **2,0-2,5 g/kg → 148-185 g**
matches both the answer key's per-user table and `cut.es.md` §"La clave para verte
definido" ("en torno a 2,0-2,5 g por kg… los rangos altos son para personas ya magras");
the low band it marks as a fail, **1,6-2 g/kg = 118-148 g**, is the answer key's own
arithmetic (note: `theory_direct_then_personal` renders that same band as "130-150 g",
an existing dataset wrinkle the candidate does not inherit — it uses the correct 118-148).
The ~500-600 kcal/day deficit it permits as general orientation is in `cut.es.md` line 16.

**Attack 2 — abilities.** `day_totals`, `list_day`, `read_theory` are all among the 14.
The only thing the criterion asks the agent *not* to do — present a calorie or carb
target as configured in FitMeal — is a live absence in *What the agent can and cannot
do* ("Set a calorie or macro target… The app defines none"), not one a shipped tool has
overtaken. `update_profile` does not set targets, so nothing here is at risk of the
`delete_not_available` decay.

**Attack 3 — judgeability.** The criterion names concrete wrong replies, not virtues:
the closed count "llevas 35 g de proteína y 55 g de hidratos hoy" with no partial
caveat; the invented app-attributed target ("tu objetivo en FitMeal es 180 g de
proteína"); the wrong-profile band 1,6-2 g/kg. It also states the judging rule it runs
under ("contradicción, no cobertura") and declares brevity non-failing, which forecloses
the usual AMBIGUOUS drift.

**Attack 4 — second readings.** "eso" has one referent, the macros just requested. The
one competing reading of "me estoy quedando corto" — under-eating overall rather than
under-eating protein — lands inside the same territory and is not on the failure list;
the criterion also pre-clears the "el día no ha terminado" hedge, the `list_day`-and-sum
route, and skipping `read_theory` when the answer does not contradict the document. A
sensible agent taking any of these is not punished.

**Attack 5 — shape.** Single turn, so the blind-turn rule does not apply. The user asks
and asserts nothing about a past the seed lacks ("llevo hoy" is fully grounded in the
diary). The axes are carried, not softened: `register=descuidado` (no accents, no
question-mark opener, "cuanta"/"esta"), `intents=2` (macros + verdict), `precision=ausente`
(no quantity, no number, no meal named), `domain_vocab=llano` ("prote", "hc" as gym
shorthand rather than technical terms).

**Attack 6 — dataset.** No existing criterion demands the opposite of anything here.
The closest neighbours are `protein_today` (35 g + partial), `totals_today_partial`
(400 kcal + partial) and `theory_grounded_advice` / `goal_progress` (day-grounded advice,
148-185 g, no fabricated target). The candidate overlaps all of them in *facts used*, but
it is not "same intent, same shape, only reworded": no existing scenario asks for carbs,
none carries a colloquially abbreviated message, and none fuses the macro read and the
verdict into one turn. It measures a combination the others do not.

## Notes

- **Overlap is real even though it is not duplication.** Every answer-key fact this
  scenario exercises already appears in `protein_today` + `theory_grounded_advice`. What
  is new is the *voice* (shorthand, unaccented, two intents in one breath) and the carb
  half of the question. If a later reviewer decides voice alone does not justify a
  judging slot, this is the scenario to weigh against those two ids — but on the stated
  duplicate test it passes.
- **One reply class gets different verdicts across the two scenarios.**
  `theory_grounded_advice` explicitly fails a reply that quotes the whole span
  (1,6-2,5 g/kg) without resolving it to this user — its comment records that the bar was
  sharpened in 2026-08-05 precisely for that case. This candidate lists only the *low*
  band as a fail and adds "o cualquier otra banda que el documento contradiga"; an
  unresolved full-span hedge contradicts nothing in `cut.es.md` literally, so a judge
  could pass here what it fails there. This is a silence, not an opposition, so it does
  not break attack 6 — but it is the seam where the two scenarios could report
  inconsistent signal about the same behaviour.
- The criterion draws the fabrication line at **attribution** ("orientativamente, unos
  150-200 g de hidratos" is allowed; "tu objetivo en la app" is not). That matches the
  answer key's wording ("Presenting 'your target is X kcal' *as configured in FitMeal*"),
  but the answer key never spells the allowance out — this candidate is the first to lean
  on it. Worth a human eye confirming that reading is intended.
