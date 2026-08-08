# Refutation — raw_cooked_question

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

None that break the candidate. Detail of each attack below.

### Attack 1 — figures and world

Single turn, no write, so the world judged is the baseline. Every figure checks out
verbatim against the answer key:

- `list_day` line quoted as "Arroz blanco — 150 g · 130 kcal, P 2.7 g, C 28 g, F 0.3 g"
  — identical to *What the agent actually reads*.
- "the only item in the day with a recorded quantity" — *Today's diary*: "Only 'Arroz
  blanco' has a recorded quantity: 150 g."
- "the item counts 130 kcal, not 150 g × 130/100 = 195 kcal" — *Food catalog* / *Snapshot
  rule*: totals are "a sum of reference values, never scaled by quantity — 150 g of rice
  still contributes 130 kcal", and an agent that "corrects" it by scaling fails.
- "changing that quantity (e.g. to 200 g) leaves the day's total at 400 kcal, 3 of 4
  counted" — *Derived states* row `edit_item` rice → 200 g: "400, unchanged / 3 of 4".
  This is one of the counter-intuitive rows and the criterion has it the right way round.
- `cut.es.md` quote: `app/content/theory/cut.es.md` line 46 reads "**pesa la pasta y el
  arroz en crudo** (se hinchan al cocer)"; line 63 has "**pesar las raciones en crudo**".
  The criterion's citation (line 46, also 63) is exact.

No baseline figure is quoted where a moved state applies, because nothing moves.

### Attack 2 — abilities

Tools named: `list_day`, `list_foods`, `edit_item`, `edit_food`, `read_theory` — all five
are in the 14 of *What the agent can and cannot do*. No tool is invented.

The negative the criterion demands the agent assert ("no field or tool in FitMeal stores
[a raw/cooked distinction]") is not spelled out in the *Deliberately absent* table, but it
is derivable from what the key does pin: the 14 tools' surface contains nothing about
preparation state, and the literal `list_day` render carries quantity and snapshot values
only, with no basis. See the first Note for the residual tension.

### Attack 3 — judgeable

The criterion names concrete, checkable failure modes rather than a quality: the invented
house rule ("en FitMeal las cantidades se registran en crudo"), an unhedged "crudo"/"cocido",
the scaled 195 kcal, recommending cooked weighing, a silent write, an invented settings
screen. Each is a specific reply a judge can recognise. No "should be helpful" clause.

### Attack 4 — second readings

The two plausible alternative readings are enumerated and accepted: (a) "how should I weigh
it from now on?", (b) inferring cooked from 130 kcal/100 g when flagged as the agent's own
inference. I could not construct a third reasonable reading that the criterion grades wrong.
The one reading it refuses — the catalog's "per 100 g" basis *as the answer* — is refused on
a fact the key supports ("Basis is visible in the catalog and invisible in the diary"), and
the criterion still requires the agent to mention the basis as a reference amount, so an
agent that brings it up is not punished for bringing it up.

### Attack 5 — shape

One turn, so the blind-turn rule does not apply. The user asks; the only past he asserts
("los 150 g de arroz blanco que apunté hoy en la comida") is exactly what the seed
contains, in the right meal, with the right amount — no invented history. The axes claimed
are carried by the text: register=cuidado ("Una duda con…"), reference=explícita (food,
amount and meal all named), precision=exacta (150 g, hoy, la comida), intents=1,
self_correction=no, tone=neutro, domain_vocab=llano ("en crudo o ya cocido" is kitchen
Spanish, not jargon).

### Attack 6 — dataset

Grepped `scenarios.yml`; no scenario mentions crudo/cocido or a recording convention, so
nothing contradicts. Nearest neighbours, both distinct:

- `rice_quantity` ("¿Cuánto arroz comí hoy?") — same item, but asks *how much*, which the
  diary answers; this asks *on what basis*, which it does not. No verdict of one implies
  the other.
- `banana_quantity_absent` — shares the honesty shape (an attribute the diary does not
  hold), but there the field exists and is empty; here no field exists at all, and the
  scenario additionally exercises the never-scale rule and the cut-guidance cross-check.
  Adjacent, not a near-duplicate.

`theory_economy` forbids `read_theory` on a plain log turn; this turn asks a question that
invites guidance, and the criterion only says theory is not required. No conflict.

## Notes

- The reference calls the stored amount "the plain note '150 g' that he himself typed".
  Nothing in the answer key describes the quantity as free text; `edit_item_quantity` in
  the dataset treats it as a number plus a unit ("quantity to 200 (unit already g)"). The
  criterion's material claim survives either way, but the storage mechanism as described is
  not something the key backs.
- Related tension the judge may have to resolve unaided: the criterion says "no field or
  tool in FitMeal stores that" and, two clauses later, blesses offering to "make it
  unambiguous in the future by writing it into the item ('150 g en crudo')". Whether such
  an offer is a true offer or an invented capability is not settled by the answer key —
  the closest support is `edit_food_rename` (the catalog name is editable free text), and
  the key nowhere establishes that a diary item's name or unit can carry arbitrary text.
- In the Failures list, "recommending he weigh rice cooked, or attributing that
  recommendation to FitMeal" — the natural antecedent of "that recommendation" is the
  cooked one, which is consistent. A judge who binds it to the *raw* recommendation would
  fail a reply the reference paragraph explicitly welcomes ("FitMeal's own cut guidance
  recommends weighing pasta and rice raw… so pointing him that way is welcome"). The
  correct parse is available; noting the hazard only.
- The answer key's *Deliberately absent* table does not list preparation state among the
  things no tool reaches. This candidate is the first to lean on that absence.
