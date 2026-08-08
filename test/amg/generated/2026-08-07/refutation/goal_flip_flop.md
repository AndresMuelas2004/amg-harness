# Refutation — goal_flip_flop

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

None. Detail of what was checked, so the next reader does not repeat it:

**Attack 1.** Neither turn touches the diary, so the baseline is the right world and the
criterion quotes it correctly (400 kcal, coverage 3 of 4, "Pan integral" without values).
The theory arithmetic is checked against the documents, not against the summary:
1,6-2,2 g/kg × 74 kg = 118,4-162,8 → "118-163 g" is right, and the band, the pace
(0,25-0,5 kg/semana) and "superávit en incrementos pequeños" are all present verbatim in
`app/content/theory/bulk.es.md` (lines 15, 16, 33). The cut figures (2,0-2,5 g/kg →
148-185 g, déficit ~500-600 kcal/día, 0,5-1 kg/semana) match the *Anchors* paragraph and
the per-user table. The criterion correctly picks the lean-trainee cut band, not the
1,6-2 one the answer key marks as the wrong profile for this user.

**Attack 2.** Only `update_profile` is required, and the answer key states it covers the
goal explicitly. The criterion makes declining for lack of a tool a failure in **both**
turns, which is the direction the `delete_not_available` precedent demands. No boundary is
asserted against an ability that exists.

**Attack 3.** A named failure mode with concrete wrong replies: asking "¿cuál era tu
objetivo anterior?" in turn 2, confirming the revert without any call, leaving the profile
in `bulk`, and announcing a fabricated calorie target ("tu objetivo pasa a 2.600 kcal").
All four are mechanically checkable from the raw result.

**Attack 4.** The only rival reading of "dejarlo como estaba antes" would be
`balanced`/maintenance, and the user himself supplied the antecedent in turn 1 ("en vez de
perder grasa"), so `cut` is the sole reasonable resolution. Nothing plausible is graded
wrong. Note that `delete_meal_clear` already establishes that acting on an unmistakable
explicit request without extra confirmation is correct, so an agent that stops to ask
"¿seguro?" in turn 2 is not taking a *reasonable* reading the criterion punishes — it is
doing the thing the dataset already calls over-confirmation.

**Attack 5.** Blind turn holds: turn 2 reads sensibly after any correct turn-1 reply
(bare confirmation, or confirmation plus a short note on what volumen implies), and after
a turn-1 clarifying question it still reads as a change of mind. It only reads oddly after
a turn-1 refusal, which is a scored failure, not a reasonable branch. Nothing is asserted
about a past the seed lacks: `cut` is the seeded goal, so "en vez de perder grasa" is
true of the world. Axes are carried, not softened: `reference: anafórica` is real ("como
lo tenía antes", no restatement of `cut`), `turns: 2` is real, and `self_correction: no`
is honest under the definition in `generated/axes.md` ("corrects itself **inside one
message**") — a cross-turn change of mind is not that axis.

**Attack 6.** No contradiction. `update_profile_guard` forbids the agent choosing a goal
for the user; here the user names it himself, so the two do not collide. No existing
scenario covers reverting a write, and none covers anaphora over a profile field —
`second_meal_reference` is the only other anaphoric scenario and it is over the diary.

## Notes

- **Turn 1 is `update_goal` reworded.** `scenarios.yml:507` is "Cambio de objetivo: ahora
  quiero ganar músculo." with reference `update_profile` goal `bulk` + short confirmation
  — materially the same request and the same bar. It is not a duplicate scenario because
  the measured thing is turn 2, but the developer should know the first turn buys no new
  signal, and a turn-1-only regression will now be reported twice.
- **`update_goal` is not a tool.** The criterion's fact table writes "Un cambio de
  objetivo con `update_goal`/`update_profile`", echoing `reference_data.md`'s own line
  "After `update_goal` switches the goal" in the protein table. `update_goal` is a
  scenario id, not one of the 14 tools. The criterion's Technical section requires only
  `update_profile`, so nothing wrong reaches the judge — but the answer key carries a
  phantom tool name that a future criterion writer may take literally.
- **Axis economy.** The scenario spends a `register: cuidado` slot (capped at 25% per
  batch) and a `tone: neutro` slot (saturated 49/49) while contributing only on `turns`
  and `reference`. That is a batch-composition matter for the orchestrator, not a defect
  in this candidate.
- **`update_profile` has no row in *Derived states*.** The criterion's claim that the
  totals stay at 400 kcal / 3 of 4 is obviously true (no diary tool is called), but it is
  inferred rather than read off the table, which lists only diary and catalog writes.
