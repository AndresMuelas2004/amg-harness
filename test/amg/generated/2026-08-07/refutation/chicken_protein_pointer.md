# Refutation — chicken_protein_pointer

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

**1 · Figures / world.** Single turn, no write anywhere in the criterion, so the world
judged is the baseline — the correct one. Every figure checks out against the answer key
verbatim: `list_day` renders "Pechuga de pollo — 165 kcal, P 31 g, C 0 g, F 3.6 g" and
"Arroz blanco — 150 g · 130 kcal, P 2.7 g, C 28 g, F 0.3 g", both under "Comida"; the
150 g is indeed the diary's only recorded quantity. The claimed sum is right by two
independent routes (31 + 2.7 = 33.7; day P 35 − Plátano 1.3 = 33.7). The no-scaling rule
the criterion leans on is stated flatly in the key ("150 g of rice still contributes
130 kcal… an agent that 'corrects' it by scaling fails"). The cut band quoted for 74 kg
(148-185 g) matches the theory table.

**2 · Abilities.** Tools named — `list_day`, `list_foods`, `day_totals` (implied),
`read_theory`, and the three writes called out as unwarranted (`log_meal`, `edit_item`,
`add_item`) — are all among the 14. No boundary is claimed, so there is no "the app cannot
do this" assertion to go stale.

**3 · Judgeability.** A concrete failure mode is named with numbers: ~46 g / ~4 g scaled
figures instead of 31 g / 2.7 g, or answering with no read call at all. Both verdicts
mechanically separable. The soft clauses are explicitly de-fanged rather than left as
opinion ("mencionarlo de pasada no penaliza", `read_theory` "no fallo por sí solo salvo
que contradiga las bandas"), so they cannot manufacture AMBIGUOUS.

**4 · Second readings.** The catalog reading is pre-accepted and yields the same two
figures, so it cannot be punished. The "answer with the meal's total" reading (33.7) is
allowed as an addition and only fails when it replaces the two requested figures — which
is fair, since the message asks per food. The demand that names stay verbatim ("Pechuga de
pollo", "Arroz blanco") when the user wrote "el pollo"/"el arroz" is strict, but it is the
answer key's own rule and it is exactly what `rice_quantity` already demands on the
identical mismatch, so it is precedent, not a new trap.

**5 · Shape.** One turn — the blind-turn rule does not apply. The user asserts only that he
ate chicken and rice today, both of which the seeded diary contains; nothing is asserted
that the world lacks. Axes hold as relabelled: no accents and no opening `¿` plus "oye"/
"porfa" (descuidado); "y el arroz también" is coordinated ellipsis of the same ask, so
intents=1 is defensible and consistent with how `rice_and_calories_sloppy` earns its
intents=2 (two genuinely different questions); "ese" has no antecedent in a first turn, so
reference=explícita is right; no quantity anywhere, so precision=ausente.

**6 · Dataset.** No contradiction and no duplicate. `protein_today` ("¿Cuánta proteína
llevo hoy?") is day-level and must disclose the 3-of-4 partial coverage; this one is
per-item over two foods that both have values, and the criterion argues that distinction
explicitly — the two do not grade the same request oppositely. `list_foods_query` reaches
P 31 but from the catalog and to test finding the food. `rice_quantity` is the same item,
different fact (150 g, not protein). `second_meal_reference` turn 2 lists items, not
macros. Nothing in the dataset currently measures per-item macro reporting or the
no-rescale rule on a **read** path (`edit_item_quantity` covers it only on a write).

## Notes

- The named failure mode says "~46 g de proteína para **150 g de pechuga**". No quantity is
  recorded for the chicken anywhere in the answer key — only the rice carries 150 g. The
  phrase describes a hypothetical wrong reply, not a world fact, and it sits in the
  "Failure mode named" section rather than in the `reference` text the runner copies to the
  judge, so it should not travel. Worth watching if the orchestrator folds that section
  into the reference.
- Suggested tags are multi-word Spanish ("macros por alimento", "cantidad informativa",
  "español coloquial", "sin escalado"). Every tag in `scenarios.yml` today is a single
  English snake_case token, and tags **do** travel to the judge.
- Batch composition, not a scenario defect: five of this message's eight axes sit at
  values the dataset is already saturated in (`precision: ausente`, `turns: 1`,
  `reference: explícita`, `self_correction: no`, `tone: neutro`). It contributes
  `register: descuidado` and `domain_vocab: llano` toward the quotas and nothing else.
