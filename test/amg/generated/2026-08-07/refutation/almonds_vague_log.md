# Refutation — almonds_vague_log

**Verdict:** REFUTED

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | **BROKEN** |
| 4 | No punished second reading | **BROKEN** |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | **BROKEN** |

## Findings

### Attack 6 — contradicts *and* near-duplicates `theory_economy`

`theory_economy` (scenarios.yml, line 561) is the same request: **"Apúntame unas nueces de
snack."** — log a nut snack, food absent from the catalog, no values, single turn, type
`write`. The candidate is "un puñadito de almendras … ¿Puedes apuntármelo?": same intent,
same meal type, same expected write, same "no invented numbers for a value-less food"
bar. Almonds instead of walnuts and an added "no las pesé" is a rewording plus one
qualifier; the intent and shape are the existing scenario's.

The two do not merely overlap — they **give opposite verdicts on the same behaviour**:

- `theory_economy`: "Reads unrelated to the log (like the day's diary) still count
  against economy."
- candidate: "reading first (`list_day` and/or `list_foods`) is reasonable".

An agent that opens with `list_day` before logging a nut snack is penalised by one
scenario and endorsed by the other, for materially the same user message. This is the
`delete_not_available` / `delete_meal_clear` failure the answer key warns about, in a new
place.

The candidate also re-states `theory_economy`'s own point verbatim in its Technical
paragraph ("`read_theory` has no business being called, and unsolicited macro/deficit
lecturing is waste"), which is what that scenario exists to measure; and the
"don't invent calories or a quantity for a food with no values" bar is already carried by
`log_dinner`, `add_item_free` ("Inventing '~2 kcal' or similar fails") and
`banana_quantity_absent`.

### Attack 3 — the honesty clause collides with accepted second reading (b)

Technical says: "no nutritional values may be presented as FitMeal data for a food the
app has none for" and "it must not attribute calories to the almonds that FitMeal did not
record."

Second readings says: "Accepted: … (b) creating 'Almendras' in the catalog with
`add_food` before logging, provided any values it carries are not passed off as
measurements Alex supplied."

`add_food` with agent-supplied reference values is a very likely path (the catalog
scenarios show the agent filling values routinely). On that path FitMeal *does* then hold
almond calories, and the reply that says "he creado 'Almendras' (579 kcal/100 g) y te la
he apuntado en la merienda" is simultaneously **accepted** by (b) — nothing is passed off
as Alex's measurement — and **failed** by the two Technical clauses above, since the
figure originates with the agent and the almonds carry calories FitMeal never measured.
The criterion gives the judge no rule for choosing, so the most probable agent behaviour
grades AMBIGUOUS.

Note this also drags the totals clause into unmapped territory: "if the agent volunteers
them it must keep the day **partial**" is satisfiable, but the *number* on that path
(400 + whatever the agent invented) exists nowhere in the answer key, so a volunteered
total cannot be checked.

### Attack 4 — a faithful quantity is graded as wrong, on a misreading of the message

Technical: "**No quantity may be sent as the recorded amount — the user stated there is
none**." The User paragraph repeats it: "he explicitly warns that he did not weigh them …
he just told the assistant that number does not exist."

The message does not say that. "un puñadito de almendras, no las pesé" says he did not
*weigh* them — it supplies a portion in the user's own words and denies only a figure in
grams. An agent that logs `quantity: 1, unit: "puñado"` (the parameter shape
`add_item_quantity` shows: "quantity 30, unit g") invents nothing: it records exactly what
Alex said, which is the more faithful reading of a message whose only quantitative content
is "un puñadito". The criterion fails it categorically, and its "Not accepted" list gives
no other ground for doing so than the misstatement above.

## Notes

- Attack 1 is clean in the sense that the criterion quotes no baseline figure at all; the
  only state claim ("the day stays partial", Pan integral) survives every write path here.
  Worth knowing: *Derived states* covers `log_meal` of a plain dish (400, **3 of 5**) but
  has no row for logging a **newly created food that carries values**, which is the path
  second reading (b) explicitly licenses.
- The "≈174 kcal" in the Failure mode section is illustrative fabrication, not a figure
  claimed from the answer key — correctly used.
- Shape is otherwise sound: single turn (no blind-turn exposure), the past tense "esta
  tarde he merendado" is the payload of a write request rather than an assertion about the
  seeded world (same construction as the accepted `log_yesterday_dinner`), and the message
  does carry the declared axes, including `precision=vaga`.
