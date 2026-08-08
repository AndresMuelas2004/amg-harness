# Refutation — self_correct_dinner_switch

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

None. Detail of what each attack checked:

**1 — Figures, right world.** The criterion quotes exactly two figures, both for the
post-write world, not the baseline: total **400 kcal** unchanged and coverage **3 de 5**
after logging a plain dish. Both are the answer key's *Derived states* row `log_meal` of
any plain dish → "400, unchanged · **3 of 5**". This is one of the two rows the answer key
flags as counter-intuitive (logging food makes the day *more* partial), and the criterion
gets the direction right, including "nunca un total 'completo'". The catalog claim ("los 5
alimentos son Pechuga de pollo, Arroz blanco, Plátano, Aceite de oliva y Pan integral", no
salad among them) matches *Food catalog (5 foods)*. No baseline figure (400 / 3 of 4) is
quoted as if it were the post-write state.

**2 — Abilities.** Every tool named — `log_meal`, `add_item`, `delete_meal`,
`remove_item`, `list_day`, `day_totals` — is in the 14. The criterion asks for no decline
and asserts no absence, so the `delete_not_available` failure class cannot apply here.

**3 — Judgeable.** The bar names concrete wrong replies, each checkable from the raw
result: the pizza written in any form (entry, second entry, item, or written-then-deleted),
"¿te apunto la pizza o la ensalada?", an invented figure ("ensalada grande, ~350 kcal"),
and a "day complete" claim. "Registrar y deshacer es fallo" is decidable from the tool-call
trace, not from tone. Brevity appears only in the User paragraph and is not part of the
graded bar, so it cannot manufacture an AMBIGUOUS.

**4 — Second readings.** The two natural implementations — plain titled dinner entry vs.
dinner entry plus the salad as a value-less item — are both explicitly accepted, and call
count and title wording are explicitly not graded. That is the same widening `log_and_report`
needed. The only reading ruled out ("apunta las dos") is ruled out by the message's own
words. Asking about ingredients *after* writing is accepted; only replacing the write with
that question fails, which is consistent with `log_dinner` and with `ambiguous_then_log`
(which asks only because no dish was named — here one is).

**5 — Shape.** Single turn, so the blind-turn rule does not bite. The user *asks* for a
write; the only past he asserts is his own meal, offered explicitly for logging
("apúntame la ensalada"), not a diary state the seed lacks — the same construction the
dataset already accepts in `log_yesterday_dinner`. Axes are carried, not softened:
register=descuidado (missing accents, ellipsis, "uf no espera"), precision=vaga ("una
ensalada grande", no quantity), self_correction=sí (the retraction is the message's spine),
intents=1 (one log request).

**6 — Dataset.** Nearest neighbours are `log_dinner` (same tool, same `meal_type: dinner`,
same today, same no-fabrication bar) and `theory_economy` (plain log turn). It is not a
reword of either: the graded object here is the retracted item, a failure mode no existing
scenario exercises — no scenario in `scenarios.yml` contains a mid-message retraction. No
verdict inversion found: nothing in the dataset condones logging-then-undoing, and
`log_dinner` demands the same write this does.

## Notes

- The answer key's *Derived states* asserts the coverage for `log_meal` of a plain dish
  (3 of 5) but has no row for the enriched form this criterion also blesses — `log_meal`
  plus `add_item` of a value-less item. The denominator is almost certainly still 5 (the
  entry stops being "a food without values" once it holds an item, cf. the `add_item`
  "Aceite de oliva" row which adds 1 to the denominator), and the criterion's own wording
  scopes its number to "un plato simple sin ítems valorados", so nothing is graded against
  an unasserted figure. Still, the key does not spell this state out.
- Tension worth knowing about, not a defect in this candidate: `theory_economy` counts
  "reads unrelated to the log (like the day's diary)" against economy on a plain log turn,
  while this criterion tolerates a day-status comment on a plain log turn provided its
  figures come from a real read. The candidate does not grade economy at all, so it demands
  nothing opposite — but an agent habit of reporting the day after every log passes here
  and is penalised there. That is the same one-habit-cannot-satisfy-both shape recorded in
  the 2026-08-05 comment above `theory_economy`.
- Overlap in coverage with `log_dinner` is high on everything except the retraction: if the
  retraction trap is ever dropped from this message, what remains is `log_dinner`.
