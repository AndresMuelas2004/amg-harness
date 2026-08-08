# Refutation — multi_dish_dinner_runon

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | weak (see findings) |
| 4 | No punished second reading | **BROKEN** |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean |

## Findings

### Attack 4 — the criterion grades the same fact two opposite ways ("pan integral")

The Technical paragraph asserts, as a fact about the seeded world:

> "None of these dishes exists in the catalog (Pechuga de pollo, Arroz blanco, Plátano,
> Aceite de oliva, Pan integral) and the user gave no weights or values"

and names the failing rewrite explicitly:

> "mangling it into something he did not say ('bistec', 'pan integral' as a rewrite of
> his words in the *title*) fails"

The Second readings section then says the opposite about the same dish:

> "**Linking 'un cacho de pan' to the catalog's 'Pan integral'** — accepted."

The catalog *does* contain a bread. Whether "un cacho de pan" is a catalog match is a
judgement, not a fact, and the criterion states it as a fact in one section and reverses
it in another. Both branches of the pipeline are broken:

- If only the `## Reference` block ships into `scenarios.yml` (which is what the file
  format carries — every existing scenario's `reference` is the two paragraphs and
  nothing else), the acceptance is invisible to the judge. The judge is left holding
  "none of these dishes exists in the catalog" plus a worked example naming "pan
  integral" as a mangling, and an agent that does `add_item(name: "Pan integral")` — a
  reading the author himself calls accepted, and one `theory_economy` invites by
  allowing "a catalog lookup for the named food" — gets a false failure.
- If the whole file ships, the judge holds two contradictory instructions about the same
  string and returns AMBIGUOUS.

The "in the *title*" scoping does not repair this: the criterion makes the identical
semantic content (the user's "pan" written as the catalog's "Pan integral") pass in the
item-name field and fail in the title field, with no stated reason for the asymmetry.
Note that the reading it accepts is the *more* aggressive one — linking asserts
whole-grain bread when the user said only "pan".

### Attack 3 — "worded the way he said them" has no determinable bar at the margin

The Reference demands the three dishes survive "worded the way he said them", and the
Technical paragraph fixes the three strings as `"filete a la plancha"`, `"un cacho de
pan"`, `"verdura salteada"`. The criterion strips the vague quantifier from one dish
("un poco de verdura salteada" → "verdura salteada") and keeps it on the other ("un
cacho de pan"). So the criterion does not itself obey the bar it sets, and the very
likely reply — a title or items reading "Filete a la plancha, pan y verdura salteada" —
lands exactly on that undefined margin: "pan" is either an acceptable normalization or a
dish "not worded the way he said it". This is survivable on its own (the named failure
modes elsewhere are sharp), but it compounds the attack-4 break, since the disputed
string is the same one.

## Notes

- **Attack 1 clean on the figures.** 400 unchanged and coverage 3 of 5 are the correct
  post-state for the plain single-entry form (`log_meal` of a plain dish, Derived
  states), and the criterion correctly scopes 3-of-5 to that form only.
- The enriched form (dinner entry + three value-less items) has no row in *Derived
  states*, so its coverage is not stated. It is derivable — `log_and_report` establishes
  that a value-less item joins the denominator (4 items → 3 of 5), so entry + 3 items is
  3 of 7 — and the criterion's "totals must not have grown (400 kcal)" holds in every
  accepted form. Not a missing rule.
- **Attack 6 clean, but the neighbourhood is crowded.** `log_dinner` ("Apúntame una
  tortilla francesa para la cena.") is the same intent, same tool, same meal type and
  same headline failure (no fabricated calories or quantity); `theory_economy` covers the
  plain-log economy point. What this candidate adds that neither has is multi-dish
  survival and vague quantifiers ("un cacho", "un poco de") that invite a
  question-instead-of-writing. That is enough to not be a duplicate, but the margin is
  thin — the reviewer should confirm the multi-dish check is what they want the slot for.
- No contradiction found with `ambiguous_then_log` (that scenario demands a question only
  when no dish is named; three dishes are named here).
- Axes hold: run-on with no punctuation and no accent on "apuntame" (register=descuidado),
  "un cacho"/"un poco de" (precision=vaga), "la cena" named outright
  (reference=explícita), one intent, one turn.
