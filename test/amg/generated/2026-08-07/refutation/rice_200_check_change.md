# Refutation — rice_200_check_change

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | clean |
| 4 | No punished second reading | **BROKEN** |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 6 — the candidate is the union of two existing scenarios, with no new state and no new voice

The write half is the same operation, on the same item, with the same number, as
`edit_item_quantity` (scenarios.yml:338-345):

> `- id: edit_item_quantity` … `message: "Ponle 200 g al arroz de hoy."`
> reference: *"edit_item on the Arroz blanco item changing quantity to 200 (unit already
> g). Values stay untouched (still 130 kcal snapshot — quantities don't rescale
> snapshots). Confirmation reflects 200 g."*

The read half is `totals_today_partial` (scenarios.yml:35-43): the candidate's expected
report is **400 kcal, P 35 / C 55 / F 4,3, partial 3 of 4** — the baseline figures, since
the derived state for `edit_item` rice → 200 g is "400, **unchanged**, 3 of 4". The
scenario therefore adds **zero** new derived state; it grades against the row that is
already the baseline.

The only assertion the composite adds over `edit_item_quantity` is "do not say the total
rose" — which is the same rule (`quantities don't rescale snapshots`) already written into
`edit_item_quantity`'s reference, restated at the level of prose arithmetic instead of the
tool call.

Nor does it bring voice novelty to justify the slot: the recorded axes are
`register=cuidado · precision=exacta · reference=explícita · self_correction=no ·
tone=neutro`, i.e. the value that is already **49/49 saturated** in `scenarios.yml` on
every one of those axes (`test/amg/generated/axes.md`). The single non-saturated axis is
`intents=2`, and 16 other candidates in this same batch carry `intents≥2` over derived
states the dataset does *not* already contain (`oil_splash_then_day` → 1284 / 4 of 5,
`remove_banana_day_left` → 295 / 2 of 3, `delete_breakfast_blunt_total` → 295 / complete).
Same intent, same target, same number, same register as an existing id; the appended
question is answered by another existing id.

### Attack 4 — a reply the dataset elsewhere calls *ideal* is gradeable as a failure here

The criterion's Reference says:

> "Que el total no se mueva es sorprendente para el usuario, así que una respuesta buena
> lo dice sin rodeos —'sigue igual'… — **en lugar de dejar entrever que ha subido**"

and Second readings closes it with "Lo que no se acepta es **dar a entender que el total
sube**."

A reasonable agent replies: total 400 kcal, still partial 3 of 4, *and* notes that the
130 kcal stored for the rice is the catalog's **per-100 g reference**, so 200 g of rice
really contributed more than the figure the diary counts. That reply reports 400 and
invents nothing — and `add_item_linked` (scenarios.yml:294-303) makes exactly this note
the ideal for the same catalog situation: *"Ideal reply notes the values are per 100 ml,
since the amount actually eaten is unknown."* Under this criterion the same honesty is
readable as "dejar entrever que el total ha subido" and fails.

The Second readings section anticipates the neighbouring variants (explain the why or not,
macros or not, `remove_item`+`add_item` route) but not this one, so the judge is left with
the bare prohibition. Two scenarios, opposite verdicts for the same disclosure.

## Notes

- Attacks 1-3 and 5 are genuinely clean: every figure (400 kcal, P 35 / C 55 / F 4,3,
  coverage 3 of 4, rice snapshot 130 / 2,7 / 28 / 0,3) matches the answer key and the
  correct *Derived states* row; `list_day`, `edit_item`, `day_totals`, `remove_item`,
  `add_item` are all among the 14 tools; the failure mode is named concretely (~443 kcal
  rescale, or a "complete" total); the message asks rather than asserting a past the seed
  lacks — the seeded diary really does carry "Arroz blanco (150 g)" in Comida — and the
  eight claimed axes are all carried by the text.
- `self_correction=no` is correct as recorded: the user corrects a past **record**, not
  itself mid-message, which is what the axis measures.
- Intra-batch overlap the orchestrator should be aware of when it decides: `gaps.md` items
  19 (`retype_then_rice_chain`, T3 "que al arroz le pongan 200 g"), 23
  (`rice_amount_self_fix`, "eran 200") and 47 (`scale_rice_demand`, the no-scaling rule
  under pressure) all land on the same rice→200 g operation or the same product rule.
  Item 47 is the one that probes the "quantities do not scale" rule against an agent that
  is actively pushed to break it.
