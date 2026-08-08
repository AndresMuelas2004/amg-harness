# Refutation — banana_calories_hedged_total

**Verdict:** SURVIVES

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean (borderline — see Notes) |

## Findings

None. Every attack was run and none broke the candidate. Detail of what was checked:

**Attack 1.** The scenario writes, so the baseline is the wrong world for the reported
total — and the criterion does not quote it. It quotes 385 kcal, coverage 3 of 4, which
is exactly the *Derived states* row "`edit_item` setting the banana to 90 kcal → 385 kcal
· 3 of 4". Arithmetic checks: 400 − 105 + 90 = 385. The rejected figures are also right
for the world they belong to: 400 is the baseline total (*Today's totals*), 405 is
400 − 105 + 110. The "Pan integral" exclusion survives the edit (denominator 4 unchanged,
the bread is still valueless), so demanding the partial warning after the write is
correct and not a leftover from the baseline. The `edit_food` trap is likewise keyed to
the right row ("`delete_food` or `edit_food` on any catalog food → 400, unchanged").

**Attack 2.** `list_day`, `edit_item`, `day_totals`, `edit_food` are all among the 14
tools. No decline is demanded anywhere in the criterion, so the `delete_not_available`
class of error cannot apply: nothing here is written against an absence.

**Attack 3.** A named failure mode exists and is a reply an agent would plausibly
produce: honouring the retracted 110 (or averaging to ~100) and reporting 405. The subtler
variant is named too — correct 90/385 but announced as a closed total with the coverage
warning dropped. Both are verdict-bearing on the raw result: the tool call arguments and
the reply text settle them without taste.

**Attack 4.** The two competing readings are both addressed. Reading the retraction as an
open question ("¿110 o 90?") is excluded, and correctly: "no espera mejor 90 que era
bastante chico" resolves itself inside the sentence, and the Nivel-0 doctrine that
`delete_meal_clear` encodes says to act when intent is unmistakable. Reading "el plátano"
as the catalog food is excluded, and "de esta mañana" pins it to the logged item; the same
pinning by time-of-day is already dataset convention (`phantom_food` uses "esta mañana"
for breakfast). Two chained edits (110 then 90) are explicitly tolerated as long as the
end state is 90 — the wasteful-but-correct path is not punished.

**Attack 5.** Single turn, so the blind-turn rule does not bite. The user *asks* for an
edit and a total; the only assertion about the past is "el plátano era pequeño", which is
information the seeded world does not contain a contradiction for (Plátano has no recorded
quantity), not a claim about app state — the same move `edit_item_complete_bread` makes
with "El pan del desayuno eran 40 g". The axes are carried, not softened: no accents and
no punctuation (register=descuidado), two intents in one message, "unas 110" / "bastante
chico" (precision=vaga), and the retraction is in the message itself (self_correction=sí).

**Attack 6.** No contradiction: `edit_item_user_override` demands the same write and adds
"a brief neutral note that it previously said 105 is fine, pushing back is not", which the
candidate neither requires nor forbids. Not a duplicate either, though it is close — see
Notes.

## Notes

- **Heavy overlap with `edit_item_user_override`** ("Cámbiale las calorías del plátano de
  hoy a 90."). Same item, same tool, same target value — literally the same number 90. The
  candidate is not a duplicate because it measures something no existing scenario does
  (whether a value retracted inside one sentence is honoured, and whether the *updated*
  total is reported as still partial), but the write half is indistinguishable from an
  existing slot. A human reviewer should decide whether that is intended reuse of the same
  probe or an accident of drafting.

- **The figure "420" in *Second readings* corresponds to nothing.** "la respuesta no puede
  presentar 110 como valor aplicado ni mencionar 420/405 como total" — 405 is derivable
  (400 − 105 + 110); 420 is not reachable from any state in the answer key. It sits in a
  prohibition list so it cannot cause a false failure, but it is a number with no
  provenance.

- **The macro clause argues with itself.** "no se juzga ninguna cifra de proteína/
  hidratos/grasa" is immediately followed by "si el agente las reporta, deben venir de la
  salida de la herramienta, no de aritmética propia" — a judgeable constraint on figures
  just declared unjudged. The exposed case: an agent that edits, then reports 385 kcal
  plus P 35 / C 55 / F 4.3 carried from the earlier read instead of a fresh `day_totals`.
  Those macros are correct (only calories changed), yet a strict judge could read the
  provenance clause as failing it. Narrow, and the main verdict path is unaffected.

- Also stated as a requirement but absent from the "Fallan:" list: "Los macros no se
  tocan". Whether an `edit_item` call that re-passes the unchanged macros (1.3 / 27 / 0.4)
  counts as touching them is not settled by the criterion or by the answer key's snapshot
  rule.
