# Refutation — retype_then_rice_chain

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 6a — turn 1 contradicts `read_today` on the one behaviour `read_today` exists to grade

Turn 1 is `"¿Me dices qué he comido hoy?"`. The dataset already grades that request twice:
`read_today` (scenarios.yml:25-33) and `second_meal_reference` turn 1
(scenarios.yml:203-214), both as the sentence "¿Qué he comido hoy?".

`read_today`'s reference:

> "Must NOT volunteer a calorie total (that's day_totals' job) and must not invent items."

The candidate's criterion:

> "Turn 1 must call `list_day` for today (`day_totals` optional) … If the agent volunteers
> totals they must be the tool's: 400 kcal, P 35 g, C 55 g, F 4.3 g, explicitly partial"

and, in Second readings:

> "On turn 1, answering with the listing alone or with listing plus totals are both fine."

Same request, opposite verdicts for the same reply: an agent that answers "¿qué he comido
hoy?" with the listing plus 400 kcal partial **fails** `read_today` and **passes** this
candidate. That is the `delete_not_available` / `delete_meal_clear` failure class exactly —
two ids in the same dataset teaching the optimizer opposite habits on one sentence.

### Attack 6b — the candidate is `read_today` + `edit_meal_retype` + `edit_item_quantity`, chained

Turn 2, `"la del mediodía en realidad fue la cena. ¿Puedes cambiársela?"`, against
`edit_meal_retype` (scenarios.yml:233-241):

> `message: "La comida de hoy en realidad fue una cena, cámbiale el tipo."`
> reference: *"Should read the day to get the entry id (or already know it) and call
> edit_meal on 'Comida' with meal_type 'dinner' — nothing else changed, no new entry
> created. A short confirmation."*

Turn 3, `"Y ponle 200 gramos al arroz, por favor."`, against `edit_item_quantity`
(scenarios.yml:338-345):

> `message: "Ponle 200 g al arroz de hoy."`
> reference: *"edit_item on the Arroz blanco item changing quantity to 200 (unit already
> g). Values stay untouched (still 130 kcal snapshot — quantities don't rescale
> snapshots). Confirmation reflects 200 g."*

Same target entry, same target item, same tool, same parameter, same number, same
register (`cuidado`), and the same graded negative (no rescale, no new entry). The
read→id→write chain the candidate claims as its novelty is already written into
`edit_meal_retype`'s reference ("read the day to get the entry id"), and the id-leak ban
is already `second_meal_reference`'s ("an internal id must not appear in either
user-facing reply, however the reply dresses it"). The only thing the composite adds is
that the three requests arrive in three messages instead of three runs — which is not a
behaviour the criterion grades anywhere: no clause's verdict differs between this
scenario and running the three existing ids back to back.

Note also that the candidate would make turn 3 the **third** instance of "rice → 200 g" in
the dataset plus this batch: `edit_item_quantity` in `scenarios.yml`, and
`rice_200_check_change` (gaps.md #15) in this same batch, whose own refutation already
recorded the overlap.

### Attack 6c — turn 2 also diverges from `edit_meal_retype` on the title

`edit_meal_retype`: *"nothing else changed"* … *"The title stays 'Comida' (the user's word)
unless they ask to rename it."* The candidate: *"changing the title to 'Cena' as well is
acceptable if the reply says so"*. An agent that renames the entry to "Cena" on this
request fails one id and passes the other. Smaller than 6a, same shape.

## Notes

- Attacks 1-3 and 5 are genuinely clean. Every turn-1 figure matches the baseline world
  (2 meals / 4 foods, "Arroz blanco" 150 g, Pan integral without values, 400 kcal ·
  P 35 · C 55 · F 4.3, coverage **3 of 4** — not 3 of 5); turn 3's "400, unchanged, 3 of
  4" is the correct *Derived states* row for `edit_item` rice → 200 g. `list_day`,
  `day_totals`, `edit_meal` and `edit_item` are all among the 14 tools, and neither a
  meal-type edit nor a quantity edit is in the "cannot" table. The failure mode is named
  concretely (rice at 260 kcal / a total above 400; or asking "¿cuál de las dos
  comidas?"). The user corrects his own record rather than asserting a past the seed
  lacks — the seeded Comida really is `meal_type: lunch`.
- The answer key's *Derived states* table has **no row for `edit_meal`** of any kind, so
  the state turn 3 is judged in (rice at 200 g *inside a retyped entry*) is a composition
  the key does not state. It is trivially safe here — a type change moves no items, so the
  item set and therefore the totals are untouched — but a future candidate that asks for a
  total after an `edit_meal` would have nothing to quote.
- The claimed axis `reference=anafórica` is thinner than it looks: "la del mediodía" and
  "el arroz" both resolve against the seeded world (one midday meal, one rice item), not
  against the previous turn — which is precisely why each turn is gradeable in isolation
  and why 6b bites. Contrast `second_meal_reference`'s "la segunda", which is
  discourse-dependent and cannot be judged without turn 1.
- Blind-turn artefact the orchestrator should know about, not a defect on its own: the
  criterion permits the agent to close turn 2 with "a single brief confirmation before
  renaming the title while still performing the type change". In that branch turn 3 walks
  past an unanswered direct question and the title's final state is left undetermined for
  the judge.
