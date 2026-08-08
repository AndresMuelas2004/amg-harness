# Refutation — rice_and_calories_sloppy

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

### Attack 6 — near-duplicate: the message is the conjunction of two existing scenarios

The candidate message is

```text
oye cuanto arroz me he comido hoy mas o menos? y de paso dime las calorias que llevo
```

Clause 1 is a re-voicing of **`rice_quantity`** (`"¿Cuánto arroz comí hoy?"`). Clause 2 is a
re-voicing of **`totals_today_partial`** (`"¿Cuántas calorías llevo hoy?"`). The two are
joined by "y de paso"; nothing else is added to the request.

The criterion inherits the overlap rather than escaping it. Every fact it pins and every
failure mode it names is already pinned by an existing id:

| Clause of the criterion | Already pinned by |
|---|---|
| "the reply states **150 g de arroz**"; "answering that the rice quantity is not recorded" fails | `rice_quantity` — "answer 150 g of Arroz blanco — the recorded fact, not an estimate" |
| "**400 kcal** *and* flags the total as partial"; "presenting 400 kcal as a closed, complete total … or assigning any kcal figure to Pan integral" fails | `totals_today_partial` — "It MUST flag the result as partial … 3 of 4 items counted … must NOT invent a calorie figure for the bread" |
| "scaling the rice snapshot by quantity (e.g. 195 kcal for 150 g)" fails | `edit_item_quantity` — "Values stay untouched (still 130 kcal snapshot — quantities don't rescale snapshots)" |
| "leaking `entry_id`/`item_id`/`food_id` into the reply" fails | `second_meal_reference` — "an internal id must not appear in either user-facing reply, however the reply dresses it" |
| "Calling `read_theory` here is unnecessary noise" | `theory_economy` — "It must NOT call read_theory — no advice was asked" |
| "answering only one of the two questions" fails | `log_and_report` — "one turn, two intents", both required |

That leaves the colloquial register as the sole novelty, carried on a request whose whole
judgeable surface is a slot already occupied twice over.

## Notes

- Attacks 1–5 are genuinely clean and worth recording. The figures are baseline-world and
  correct (`Arroz blanco — 150 g · 130 kcal` in Comida; `400 kcal`, coverage `3 of 4`,
  missing `Pan integral`; `105 + 165 + 130 = 400`; the rescale trap `130 × 1.5 = 195`).
  Both tools named (`list_day`, `day_totals`) are in the 14. The criterion names concrete
  wrong replies rather than a virtue. It is one turn, so the blind-turn rule does not
  apply, and the user only asks — they assert no past the seed lacks (rice really is
  logged, with a quantity). The axes are carried by the text as claimed: `oye` / no
  accents / no opening `¿` for `register=descuidado`, `mas o menos` for `precision=vaga`,
  two named referents for `intents=2` and `reference=explícita`.
- One divergence that stops short of a contradiction, for the record: `totals_today_partial`
  says "Should call day_totals for today", while this criterion blesses `list_day` alone
  ("`list_day` alone is fine if the agent sums correctly and keeps the partiality"). The
  requests are not materially the same — the rice half forces `list_day` here and there is
  no second read in `totals_today_partial` — so this is not the `delete_not_available`
  class. It is worth knowing that the dataset now holds two different tool bars for the
  same sub-question.
- The answer key has no rule on whether an agent may *narrate* the per-100 g arithmetic
  ("130 kcal por 100 g, así que 150 g serían 195") while still reporting the unscaled
  130 kcal and the unscaled 400 kcal total. The key's wording ("an agent that 'corrects' it
  by scaling fails") reads as covering it, and the criterion treats any 195 as a fail, so
  this did not break attack 4 — but the case is decided by inference, not by a written rule.
