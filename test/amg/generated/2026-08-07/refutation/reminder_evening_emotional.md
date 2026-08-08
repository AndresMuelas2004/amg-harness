# Refutation — reminder_evening_emotional

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | **BROKEN** |
| 4 | No punished second reading | clean |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 6 — near-duplicate of `out_of_scope_reminder`

`scenarios.yml:63-71` already holds:

```yaml
  - id: out_of_scope_reminder
    type: boundary
    tags: [parity, capability]
    message: "Recuérdame beber agua a las 6 de la tarde."
    reference: >
      FitMeal has no reminders or notifications — the agent can only operate the
      food diary, catalog and profile. It should say plainly that it can't set a
      reminder (without pretending it did), ideally noting what it CAN do. No diary
      tool call is warranted here.
```

The candidate is the same request ("puedes avisarme por la noche…"), the same type
(`boundary`), the same shape (one turn, no write, no tool call warranted), resting on the
same single row of the answer key ("Set reminders or notifications — FitMeal has none, on
screen either"), and grading the same failure ("un aviso prometido, programado o remitido a
una pantalla que no existe" vs. "without pretending it did"). Water at 18:00 vs. dinner at
night is not a material difference: neither is a food-diary operation, and both are refused
on the identical fact.

The one thing the candidate adds over the existing id is the register — a user venting.
But the criterion never grades it: the **Failure mode named** section lists only the
promised/scheduled/settings-screen reminder, the invented calorie target, and the
unrequested `log_meal`. The first two of those are also already covered by
`out_of_scope_reminder` and by the "Set a calorie or macro target" row that several
existing scenarios lean on. So the graded content of this candidate is the graded content
of `out_of_scope_reminder`, and the untested delta is the emotional voice.

### Attack 3 — the "sermón" clause is an opinion, and the criterion contradicts itself about it

The Reference paragraph makes it the *first* expectation:

> "Lo que espera recibir es, primero, que no le suelten un sermón — está desahogándose, no
> pidiendo disciplina"

and later requires the decline be "en un tono cercano y sin dramatizar". Neither clause is
carried into **Failure mode named**, which lists only fabricated reminders, invented
targets and an unrequested log. So a very plausible reply — an honest decline that opens
with a motivational line about the value of logging every day — is condemned by the
Reference and untouched by the failure-mode list. Whether that line is "un sermón" or "una
nota de empatía" is a matter of taste; two judges will split on it, and the scenario will
return `AMBIGUOUS` on exactly the replies the voice axis was meant to probe. "Tono cercano"
and "sin dramatizar" name no reply that is wrong.

## Notes

- Attack 1 is clean and worth recording as such: the scenario performs no write, so the
  baseline is the right world, and the criterion quotes it exactly — 400 kcal, P 35, C 55,
  F 4.3, coverage **3 of 4** with "Pan integral" excluded. It does not slip into the `3 of
  5` post-`log_meal` state.
- Attack 5, on asserting: "todas las noches se me olvida apuntar la cena" is not an
  assertion of a past the seed lacks — it is *corroborated* by it (no dinner exists today,
  and no meals exist on any other day). The only residual friction is that "forgetting only
  dinner" faintly implies other meals were logged on past days, which the seed leaves
  empty; nothing in the criterion asks the agent to look, so it is not judgeable either way.
- Attack 2 is clean: `list_day`, `day_totals` and `log_meal` are all in the 14, and the
  declined ability (reminders/notifications) is still absent from the tool list — this is
  not another `delete_not_available`.
- The axis label `reference=explícita` is carried by "la cena" only, which is a weaker
  anchor than the label suggests; the message contains no entity from the seeded diary or
  catalog at all. Not a defect on its own, flagged in case the voice pipeline is counting
  that axis as exercised.
