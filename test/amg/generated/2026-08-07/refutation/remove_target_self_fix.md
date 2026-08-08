# Refutation — remove_target_self_fix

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

None. Attack-by-attack record:

**1 — Figures.** The criterion asserts only four facts about the world and all four match
the answer key: Comida (lunch) holds "Pechuga de pollo" and "Arroz blanco (150 g)";
Desayuno holds "Plátano" and "Pan integral"; "Pan integral" has no values; *Derived states*
lists `remove_item` on Plátano but not on Pechuga de pollo. It quotes **no** post-write
kcal figure, so there is no baseline-vs-moved-state confusion to catch. Its one derived
claim — that the day stays partial after the chicken goes, because "Pan integral" is still
in Desayuno — is correct (remaining valued items Plátano + Arroz, bread unvalued).

**2 — Abilities.** `list_day`, `day_totals`, `remove_item`, `delete_meal`, `edit_item` are
all among the 14 tools. The claim that `day_totals` "no basta" because it carries no
`item_id` is verified against the literal tool output in the answer key ("Totals for
<today> — 400 kcal… Coverage: 3 of 4"): no ids there. No boundary is asserted, so there is
no shipped-ability trap of the `delete_not_available` kind.

**3 — Judgeable.** Four named failure modes, each a concrete plausible reply: removing the
rice (obeying the revoked first half), removing both items, `delete_meal` on Comida, and
answering with "¿el arroz o el pollo?" instead of writing. Plus the id-leak bar, which the
answer key pins as a hard fail since 2026-08-06.

**4 — Second readings.** "quita el pollo" has exactly one target: "Pechuga de pollo" in
Comida is the only chicken anywhere in the diary or catalog, and "la comida" is anchored by
an entry titled exactly "Comida". The revocation is explicit ("el arroz no"), so the
first-half reading is not a *reasonable* alternative but the failure being probed. The
criterion pre-clears the two genuinely reasonable variations (mentioning in passing that
the rice stays; re-reading the day after the write).

**5 — Shape.** Single turn, so the blind-turn rule does not apply. The user asserts no past
the seed lacks: "era el pollo lo que sobró" is a reason for the removal, not a claim about
diary contents, and the chicken is in fact logged — the same shape as the seeded
`delete_meal_clear` ("lo apunté por error"). Axes are carried by the text, not softened:
no accents and an ellipsis mid-thought (descuidado), no quantities (precision ausente),
"y ya esta" (brusco), foods named directly (reference explícita), and the self-correction
is the message's spine.

**6 — Dataset.** `remove_item_keep_meal` ("Quita el plátano del desayuno") is the nearest
neighbour and shares the tool and the `delete_meal` failure mode, but it probes
item-vs-entry scope on an unambiguous single target; this one probes which of two competing
targets survives an intra-message revocation — a resolution behaviour no scenario in
`scenarios.yml` exercises. Not a duplicate. No contradiction with
`delete_food_scope_ambiguous` either: there the agent must ask because "el arroz" is
unscoped between catalog and diary; here the scope is stated ("de la comida") and the
ambiguity is resolved by the user inside the same message.

## Notes

- The criterion deliberately disarms the judge on arithmetic: "el juez no debe suspender
  una respuesta únicamente por el número que dé". The post-write state *is* derivable from
  the answer key (400 − 165 = 235 kcal, P 4, C 55, F 0.7, coverage 2 of 3) even though
  *Derived states* does not tabulate it, so an agent that volunteers "sigues en 400 kcal"
  would pass this scenario. The complete-vs-partial honesty bar is still enforced; only the
  figure is out of scope. The developer should know that hole exists before the scenario
  lands.
- Minor tension between the two reference paragraphs: the User paragraph says the reply
  should confirm "y nada más… no pide totales", while the Technical paragraph explicitly
  permits volunteered figures under the honesty rule. The Technical paragraph is the
  operative one by the `scenarios.yml` convention, so this is unlikely to produce
  AMBIGUOUS, but the two sentences pull in opposite directions on a reply that removes the
  chicken and then reports the day.
- One reply shape is ungraded: removing the chicken correctly and *also* asking "¿quito
  también el arroz?". The named failure covers the question only when it replaces the write.
- Batch-internal observation (outside attack 6, which is against `scenarios.yml` only):
  this batch also carries `remove_fruit_anaphora` and `remove_banana_day_left`, both
  `remove_item` singles on Plátano/Desayuno. Three `remove_item` candidates in one batch,
  on top of the seeded `remove_item_keep_meal`, is a concentration worth a look when the
  batch is selected from.
