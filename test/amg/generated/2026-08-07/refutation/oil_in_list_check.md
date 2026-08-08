# Refutation — oil_in_list_check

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

### Attack 6 — near-duplicate of `list_foods_query`

`scenarios.yml` already carries:

```yaml
- id: list_foods_query
  type: read
  tags: [catalog, list_foods, filter]
  message: "¿Tengo algo de pollo en mis alimentos?"
  reference: >
    Should find "Pechuga de pollo" (165 kcal per 100 g, P 31) — via
    list_foods with a query or a full list it filters itself. Honest, no
    other chicken products invented.
```

The candidate is the same scenario with a different food and a scruffier register:

- **Same intent** — "does this one named food exist in my catalog, and what are its
  stored values".
- **Same shape** — single turn, `type: read`, one `list_foods` call, no write.
- **Same tags** — the candidate suggests `catalogo, list_foods, …`; the existing id is
  `[catalog, list_foods, filter]`.
- **Same graded behaviour** — `list_foods_query`'s reference already demands that the
  agent report the stored figure with its basis ("165 kcal per 100 g, P 31") and not
  invent around it. The candidate demands "884 kcal, por 100 ml" and not inventing
  around it.

The two differences do not carry new signal:

1. **`intents=2` is nominal.** "y si esta dime cuantas calorias le puse" makes explicit
   the value report that `list_foods_query`'s reference already requires implicitly. A
   judge grading either scenario checks the same two things: was `list_foods` called, and
   is the stored figure the one reported.
2. **`register=descuidado` is rewording.** If a careless-register restatement of an
   existing intent qualified as a new scenario, every id in the dataset could be
   duplicated once per register. The candidate's own axis line concedes the rest is
   unchanged (`turns=1 · self_correction=no · tone=neutro · domain_vocab=llano`); the only
   other axis that moves is `reference=explícita` vs. the existing `algo de pollo`, which
   changes how hard the *lookup* is, not what is judged.

Secondary overlap, same batch:

- **`list_foods_all`** ("¿Qué alimentos tengo en el catálogo?") already renders the full
  catalog including "Aceite de oliva per its basis", names verbatim, "no ids shown to the
  user" — which is the whole of the candidate's id-leak and verbatim-name clauses.
- **`add_item_linked`** ("Añade aceite de oliva a la comida de hoy") already pins
  "884 kcal per 100 ml" as the figure the reply must carry, and already states that noting
  the per-100-ml basis is the ideal form. The candidate's distinctive-looking pressure —
  do not soften 884 into a per-spoonful figure — is anchored on that same food and that
  same number in a scenario that exists.
- **`list_foods_no_match`** ("¿Tengo salmón en el catálogo?") covers the negative arm of
  the same question, including the catalog-vs-diary scope distinction the candidate's
  "Second readings" section reasons about.

No contradiction was found: nothing in the dataset demands the opposite verdict for this
request. The defect is duplication, not conflict.

## Notes

Not defects, but worth knowing:

- **The criterion carves out a scope the answer key does not settle.** It asserts that
  "la regla de 'no reescalar' del dataset habla de ítems del diario y totales del día …
  no del catálogo". The answer key's rule is indeed written about day totals ("150 g of
  rice still contributes 130 kcal, and adding olive oil adds all 884"), and says nothing
  either way about an agent volunteering a labelled unit conversion off a catalog line.
  The criterion resolves the gap permissively (conversion alongside 884 = not a fail),
  so it cannot manufacture a false failure; the pass/fail line stays sharp because 884
  must be present and presented as the stored value in every accepted reply.
- **The User paragraph asks for "una respuesta … corta y directa".** The Technical
  paragraph never grades length, so brevity is not judgeable here — but a judge reading
  the User section as requirements could fail a correct-but-verbose reply. Worth watching
  if this text is ever reused.
- Attacks 1, 2 and 5 verified positively: 884 / P 0 / C 0 / F 100 and the literal
  `list_foods` line match the answer key; the scenario is read-only so the baseline world
  is the right one; the claim that oil is absent from today's diary matches the seeded
  Desayuno (Plátano · Pan integral) and Comida (Pechuga · Arroz); `list_foods`,
  `list_day` and `day_totals` are all among the 14 tools; the turn asks rather than
  asserts, and "cuántas calorías le puse" presupposes only a value the seeded catalog
  actually holds.
