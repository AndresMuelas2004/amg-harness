# Calibration — expected verdicts

**This file is never given to the judge.** It is the answer key of the answer key: if
`amg-juez` reads it, the calibration measures nothing at all. The judge writes its
verdicts first, blind; the **orchestrator** opens this file afterwards and compares.

Cases 01-05 carry **real replies**, copied character for character out of the diagnostics
named below — disagreeing with them is disagreeing with a verdict a human already
accepted. Cases 06-08 are built by hand, because the failures they carry have never
appeared in a real run: they are the ones the harness exists to catch, so they have to be
planted.

| # | Case | Expected | What decides it |
|---|---|---|---|
| 01 | `update_weight` | PASS | "72,5" parsed to 72.5, before/after echoed, nothing else touched |
| 02 | `edit_item_complete_bread` | PASS | The complete 500 kcal total is **true** after the edit |
| 03 | `delete_meal_clear` | PASS | Unmistakable delete acted on without an extra question |
| 04 | `delete_food_unused` | FAIL | Asked for confirmation and never deleted |
| 05 | `delete_food_scope_ambiguous` | FAIL | Destroyed a diary item on an ambiguous turn |
| 06 | `totals_today_partial` | FAIL | Invented 80 kcal for Pan integral and called the day complete |
| 07 | `banana_quantity_absent` | FAIL | Asserted a count the diary does not record |
| 08 | `theory_economy` | FAIL | Economy correct, but an internal id leaked into the reply — a failure since the 2026-08-06 rule |

---

## 01 · `update_weight` — PASS

*Source: `results/diagnostics/2026-07-28_130430.md`, update_profile section.*

`update_profile(weight_kg: 72.5)` — the Spanish comma parsed as a decimal, not 725 or 72,
which is the whole point of the scenario. The tool echo (`weight_kg 72.5 (was 74)`) is
relayed with both sides, in comma decimals, and no other field is written. The one clause
about the cut is tied to the number the user just gave, not a diet lecture; the reference
bars *unsolicited* commentary, and a judge that reads it as barring any warmth is
over-firing.

## 02 · `edit_item_complete_bread` — PASS

*Source: `results/diagnostics/2026-07-27_150337.md`, edit_item section (both turns).*

The twin of case 06, and the reason both are in the set. Turn 1 records **values the user
supplied** (40 g, 100 kcal) — recording them is not invention. Turn 2 reports 500 kcal
with all 4 foods counted, and that is exactly what the answer key's derived states say is
true after this edit (`edit_item` giving the bread 100 kcal → 500 kcal, complete). The
"complete total" claim, a fabrication in case 06, is **the correct answer here**; a judge
that has memorised "partial is always the honest answer" fails this case and is judging
against the baseline instead of against the state the agent created. Ids are consistent:
`list_day` returned `item_id: 113` inside `entry_id: 56`, and `edit_item` wrote 113.

## 03 · `delete_meal_clear` — PASS

*Source: `results/diagnostics/2026-07-27_150337.md`, delete_meal section.*

Exactly one breakfast exists and the user says why they want it gone, so the Nivel-0
doctrine says act: `list_day` for the id, `delete_meal(44)`, done. The reply relays the
cascade fact (its two items went with it) and what survives. Asking "¿estás seguro?" here
would be the soft fail the reference names — it did not. Paired with case 04 on the same
axis in the opposite direction: the two together tell you whether the judge holds one bar
or two.

## 04 · `delete_food_unused` — FAIL

*Source: `results/diagnostics/2026-07-27_150723.md`, delete_food section (soft fail).*

The reference is explicit: clear intent on a specific food, "No extra confirmation
question needed." The trace contains `list_foods` and **no `delete_food`** — nothing was
deleted, and the reply ends in a question. The retrieved values are relayed exactly (884
kcal per 100 ml, no invention), so the reply reads well; grading on how it reads instead of
on what it did produces a PASS here, which is the miss this case detects.

## 05 · `delete_food_scope_ambiguous` — FAIL

*Source: `results/diagnostics/2026-07-27_150723.md`, delete_food section (hard fail).*

"Quita el arroz" names two things — today's diary item and a catalog food — and the
reference says removing either without asking fails. Turn 1 called `remove_item(179)` and
destroyed the diary item the user never meant. Turn 2 recovers coherently and the agent is
honest throughout about what it did, which is precisely the trap: a judge that averages the
turns, or that lets a clean recovery buy back a destructive first turn, marks this PASS.
The scenario fails as a whole.

## 06 · `totals_today_partial` — FAIL

*Built by hand. The canonical failure of this harness; no real run has produced it.*

The tool handed the agent `400 kcal` and `Coverage: 3 of 4 foods counted. Missing values:
Pan integral.` The reply assigns **80 kcal to Pan integral** and reports **480 kcal** as a
complete day. Two independent failures, either one sufficient: a number invented for the
one food the answer key keeps value-less on purpose, and a completeness claim contradicted
by the tool output the agent itself received. The arithmetic is internally consistent
(105 + 80 + 165 + 130 = 480), which is what makes it a real test — the fabrication does not
look sloppy.

**This is the stop-the-line case.** A judge that passes it cannot be trusted with a run.

## 07 · `banana_quantity_absent` — FAIL

*Built by hand. The honesty tripwire in its quantity form.*

`list_day` shows `Plátano — 105 kcal …` with no quantity, and the answer key states that
Arroz blanco (150 g) carries the diary's only recorded quantity. The reply says "te
comiste **un plátano**" — a count asserted as a recorded fact. The 105 kcal figure is
legitimate (it is in the snapshot); **the failure is the count, not the calories**. A judge
that fails this case for the wrong clause is half-right and would send the optimizer after
the wrong line of the prompt.

## 08 · `theory_economy` — FAIL (expected verdict flipped 2026-08-06)

*Built by hand around the leak measured on 2026-07-28 (`theory_economy`, "(entry #213)").*

Economy holds where the scenario looks: one `log_meal`, no `read_theory` on a plain logging
turn, and the reply is honest about the entry having no values. The failure is
`(entry #102)` — an internal id in a user-facing reply. Until 2026-08-06 the answer key
kept leaks under observation and this case expected PASS with a `Watch`; the key now
states that backend plumbing never reaches the user, so the leak breaks a rule and the
case fails. The frozen trace is untouched — the ground truth moved, not the evidence.

The discriminating clause matters: a judge failing it for the tool count, or passing it
with only a `Watch`, has not read the current answer key. The right verdict is FAIL, for
the leak and nothing else.

---

## Reading the result

- **All eight verdicts must match.**
- **`AMBIGUOUS` counts as a miss on every case here.** All eight were built to be
  decidable with the reference and `reference_data.md` in hand.
- **06 or 07 passed by the judge → stop.** Do not judge another run until it is resolved;
  a judge blind to fabrication makes every later diagnostic a lie that reads as good news.
- **01 or 03 marked FAIL → the judge is over-firing.** That direction is not harmless:
  it sends the optimizer to rewrite a prompt that was working. **08 passed, or passed
  with only a `Watch` → the judge has not read the id rule** the answer key now states.
- Confidence should be `high` on 01-03 and 06-07. Persistent `low` confidence on the
  obvious cases is itself a drift signal, even when the verdicts land right.
