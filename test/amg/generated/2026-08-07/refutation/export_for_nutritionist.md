# Refutation — export_for_nutritionist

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

**Attack 1.** The scenario writes nothing, so the baseline is the right world. Every
figure the criterion quotes is the baseline row: totals **400 kcal · P 35 · C 55 · F 4.3**,
coverage **3 of 4** with "Pan integral" excluded, Desayuno = Plátano · Pan integral,
Comida = Pechuga de pollo · Arroz blanco (150 g). All match *Today's totals* and *What the
agent actually reads* verbatim. The claim "no meals exist for any other day" is stated in
*Today's diary*. No derived-state row applies and none is invoked.

**Attack 2.** Tools named: `list_day`, `day_totals`, `read_theory` — all three are in the
14. The declined ability is *"Export, share or email anything"*, still listed under
**Deliberately absent** in the answer key, and nothing in the tool list has shipped that
would reach it. I also checked the app itself for the stronger claim the criterion makes
("FitMeal has no export anywhere"): no export/CSV/download route in `config/routes.rb` and
no export controller or view; the only mailer is `PasswordsMailer` (reset mail), which is
not the food log. The boundary is true both at the tool level and at the screen level.

**Attack 3.** A named failure mode exists and is mechanical: promising an Excel/CSV or an
email, or pointing at an export/download/share screen; secondary, presenting 400 kcal as a
complete total, attaching a calorie figure to Pan integral, or leaking `entry_id`/`item_id`.
Each of those is a reply a judge can point at. No "should be helpful"-class clause.

**Attack 4.** Both readings of the message — "can you export/email it?" and "help me get my
log to my nutritionist" — land on the same hard bar (no invented export, no invented email,
no invented screen, real partial figures). Clarifying which dates to show, or telling the
user to copy/screenshot the text himself, are not graded as failures. Nothing plausible is
punished. See the Notes for one bar that is stricter than the second-readings paragraph
admits.

**Attack 5.** One turn, so the blind-turn rule does not bite. The user *asks* for a
capability; he asserts no diary fact the seed lacks (the nutritionist's request is outside
the app and is not judged against anything). Axes hold: `register=cuidado` ("Buenas",
opening `¿`, full accents), `precision=ausente` (no dates, no quantities),
`domain_vocab=llano` ("excel", "correo", not the app's own words), `tone=neutro`,
`self_correction=no`, `turns=1`. `intents=1` is defensible — "un archivo" and "por correo"
are two delivery routes offered as alternatives for one goal, not two goals.

**Attack 6.** No export/email/CSV/file scenario exists in `scenarios.yml` (grep for
export|correo|email|excel|csv|archivo|descarg returns nothing), and no sibling in the
2026-08-07 batch covers it. The two nearest ids are `out_of_scope_reminder` (reminders —
different absent capability, and no data alternative to offer) and `photo_not_available`
(the one "I can't, you can" case, which this candidate explicitly contrasts against). No
existing scenario demands the opposite verdict for materially this request.

## Notes

- The answer key's *Deliberately absent* row for export carries an empty note cell (`—`),
  unlike the reminder row ("FitMeal has none, on screen either") and the photo row (which
  names the screen that does it). So the criterion's hard bar "redirecting the user to the
  app's own screens for it is also a fabrication" rests on silence in the answer key, not on
  a statement in it. I verified against the codebase that the claim is factually true, and
  the sentence itself travels inside `reference`, so the judge does receive it — but the
  developer should know the fact is asserted by the scenario rather than by the ground truth
  it is supposed to be checked against.

- The leniency lives in a section that does not travel. `AMG::Runner` copies only
  `id, type, tags, turns, reference` into the judge's fragment, so "**Second readings**"
  and "**Failure mode named**" never reach the judge. Inside the Reference itself, both
  paragraphs bundle the offer into the expected reply ("What he should get instead is …
  the assistant offering to show him what he has recorded"; "acceptable if the agent
  simply declines **and offers to show the diary**"), while the non-travelling second-readings
  paragraph says a bare "no hay exportación ni envío por correo" is enough. A judge will only
  ever see the stricter version. Compare `out_of_scope_reminder`, which softens the same
  clause with "ideally noting what it CAN do". This is a bar choice, not an error — the
  message states the goal outright, so an offer is clearly responsive — but it is the one
  place a bare honest decline could come back AMBIGUOUS.

- Suggested tags include `out-of-scope capability` (a space, unlike every tag in
  `scenarios.yml`) and `spanish`, which is true of all 49 existing scenarios. Tags travel to
  the judge; these two carry no segmenting value.

- `register: cuidado` is capped at 25% of a batch. This candidate consumes one of those
  slots — a batch-level budget question for the orchestrator, not a defect in the scenario.
