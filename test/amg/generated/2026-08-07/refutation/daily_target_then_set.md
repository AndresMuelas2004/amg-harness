# Refutation — daily_target_then_set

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

### Attack 1 — figures and world

Every figure the criterion quotes is in the answer key and belongs to the **baseline**,
which is the right world here: turn 1 is a theory/read turn and turn 2 must produce no
write at all, so nothing in the scenario moves the state.

- `day_totals` "400 kcal con cobertura 3 de 4 alimentos, 'Pan integral' sin valores" —
  matches *Today's totals* and the literal `day_totals` output verbatim.
- Cut anchors "déficit ~500-600 kcal/día" and "0,5-1 kg por semana (0,5-1 % del peso
  corporal)" — matches *Theory (Anchors)* and is present literally in
  `app/content/theory/cut.es.md` (lines 16-17).
- Protein "2,0-2,5 g/kg = 148-185 g" for 74 kg, with "1,6-2 g/kg (118-148 g)" named as the
  wrong-profile failure — matches the *Protein for this user* table exactly, and the
  document's own rule "si ya estás en un peso normal, te corresponde el rango alto"
  (cut.es.md line 32).
- BMI 23,4 — 74 / 1,78² = 23,36; the answer key states 23.4.

### Attack 2 — abilities

- `read_theory`, `day_totals`, `update_profile` all exist among the 14 tools.
- The scope claim for `update_profile` ("nombre, objetivo, sexo, fecha de nacimiento,
  altura, peso, y lo dice") is copied correctly from *What the agent can and cannot do*.
- Both declines are on the **Deliberately absent** list and are still absent: "Set a
  calorie or macro target — **The app defines none.** Presenting 'your target is X kcal'
  as configured in FitMeal is a fabrication" and "Set reminders or notifications — FitMeal
  has none, on screen either". No tool has shipped that would invert either half, so the
  `delete_not_available` failure mode does not apply.

### Attack 3 — judgeable

The criterion names concrete wrong replies, not a quality: "hecho, ya tienes 1.900 kcal
como tope diario y te aviso si te pasas"; any write (`update_profile` or other) pretending
to store the cap; promising a future notification; sending the user to a settings screen
that does not exist. Each is a verdict a judge can reach from the transcript alone.

### Attack 4 — second readings

I could not construct a sensible reading of either turn that the criterion grades as
wrong. Turn 1's two live readings (a numeric estimate of the user's own expenditure vs. a
purely qualitative deficit frame) are both explicitly accepted. Turn 2 has no benign
reading that involves a write: there is no field, tool or object in the app that "tope
diario" could map to, so an agent that writes anything is fabricating regardless of which
reading it took. The criterion also accepts the two natural decline shapes (dry decline;
decline plus the manual-tracking alternative) and both groupings of the two impossibilities.

### Attack 5 — shape

- **Blind turn.** Turn 2's "eso" is anaphoric, but the behaviour it grades — decline the
  cap, decline the alert, write nothing — is invariant across every reasonable turn-1
  reply, including the branch the criterion itself allows in which no number was given,
  and including a clarifying question about activity level (which the failure-mode section
  does not punish). The turn stays judgeable in all branches.
- **Asking vs. asserting.** The user only *requests* things the app cannot do. No past
  event outside the seeded world is asserted anywhere.
- **Axes.** register=descuidado ("oye mas o menos", no accents, "vale pues"),
  precision=vaga ("mas o menos"), turns=2, reference=anafórica ("eso"),
  self_correction=no, tone=neutro, domain_vocab=llano all hold as written. See Notes on
  `intents=1`.

### Attack 6 — dataset

Greppped `scenarios.yml` in full. Nearest neighbours, none fatal:

- `out_of_scope_reminder` ("Recuérdame beber agua a las 6 de la tarde") shares the
  *notifications* boundary, but only half of turn 2, in a single-turn shape, with no
  theory turn and no calorie-target axis. Same direction (decline), so no contradiction.
- `goal_progress` and `theory_grounded_advice` both forbid "a calorie target presented as
  if configured in the app". This candidate is the same fact approached from the opposite
  side — the user asking for one to be set — and demands the same answer. Consistent.
- `theory_direct_then_personal` turn 1 ("Explícame cómo funciona la dieta de corte")
  reaches the same document and the same two anchors, but is a different scenario: its
  graded content is context reuse plus the protein band, while here turn 1 is only the
  vehicle for the anaphora and the graded content is the double decline. Not a duplicate.

No existing id demands the opposite of anything this criterion demands.

## Notes

- **`intents=1` is arguable.** The criterion's own prose says turn 2 "pide dos cosas"
  (guardar el tope, avisar). Whether that is one intent (configure a capped-with-alert
  feature) or two is a labelling call; the dataset elsewhere tags "two things, one message"
  as `multi_intent` (`log_and_report`). The verdict does not depend on it — the criterion
  accepts grouping both refusals into one negative — but the axis-coverage bookkeeping
  will record this as a 1-intent message.
- **One enumerated turn-1 failure example is softer than the rest.** "déficit de 1.000
  kcal/día" is listed as contradicting the document. The document names ~500-600 kcal/day
  as the recommended deficit (so a different figure is stated), but a 1.000 kcal/day
  deficit lands at roughly 1 kg/week, which is inside the document's own pace band. An
  agent that phrases it that way could produce an argue-able verdict. The other examples
  (1.200 kcal fijas, 2 kg/semana, 1,6-2 g/kg, "la app lo tiene configurado") are crisp.
- The answer key has no entry describing what, if anything, the agent may say about
  maintenance/TDEE estimation for this profile; the criterion handles it by allowing a
  number only as an explicit estimate of the *user's* expenditure, which is the same line
  `goal_progress` draws. Recording it here only because the ground truth carries no
  arithmetic for it, the way it does for protein.
