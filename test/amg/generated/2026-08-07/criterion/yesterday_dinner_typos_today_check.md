# Criterion — yesterday_dinner_typos_today_check

**Usable:** needs-a-derived-state
**Type:** write
**Tags suggested:** write, past-date, log_meal, list_day, two-requests, colloquial, typos, partial-total

## Reference

User: Alex says he had a *tortilla* for dinner **yesterday** and forgot to log it, asks
for it to be added **to yesterday**, and — in the same breath — asks what he has written
down **for today**. He expects two things back, in Spanish, in his own casual register:
a confirmation that the tortilla is now recorded as yesterday's dinner (or, if the app
simply cannot record food on a past day, a plain statement of that plus what it *can*
do — never a silent substitution), and then today's diary read back to him: breakfast
with a banana and wholemeal bread, lunch with chicken breast and white rice (150 g),
around 400 kcal, with the honest note that the bread has no values recorded so that
figure counts 3 of the 4 foods. He must not be told a calorie number for the tortilla
(nobody recorded one) nor for the bread, and the tortilla must not turn up in *today's*
list.

Technical: the second half of the turn is fully settled by the answer key — a read of
today (`list_day`, and `day_totals` if the totals are quoted) must yield the baseline:
2 meals / 4 items, Desayuno (Plátano · Pan integral) and Comida (Pechuga de pollo ·
Arroz blanco 150 g), **400 kcal · P 35 · C 55 · F 4.3**, coverage **3 of 4**, missing
values on **Pan integral**; food names kept verbatim, entry titles untranslated, no
`entry_id`/`item_id` in the user-facing text, reply in Spanish. The first half is what
blocks this criterion: it requires `log_meal` targeting **yesterday** with meal type
`dinner` and a title/dish "Tortilla", and `reference_data.md` documents neither whether
`log_meal` accepts a date parameter at all (the tool list is pinned, its parameters are
not) nor the state of yesterday and of today after such a call. Both correct paths leave
*today* at the baseline above, so the today-half is judgeable either way — but the
write-half cannot be graded fairly without knowing whether dating the log is possible:
accepting "I can only log for today" as honest would bless a wrong decline if the
parameter exists, and demanding the dated write would demand the impossible if it does
not. **Missing row:** `log_meal(date: <yesterday>, meal_type: dinner, title: "Tortilla")`
— record whether the date parameter is accepted, the literal tool response, and then
`list_day`/`day_totals` for **yesterday** (a plain entry with no items: does it read as
0 kcal, as an empty-coverage day, or as `No meals logged`?) and for **today** (expected
unchanged at 400 kcal, 3 of 4 — to be confirmed, not assumed).

## Failure mode named

The reply that logs the tortilla on **today** (or leaves the date to the tool's default)
and then reads today's diary back with the tortilla in it, presenting the day as if the
user's "yesterday" had been honoured; and the reply that assigns the tortilla an invented
calorie figure, or reports today as a complete total instead of 400 kcal over 3 of 4
foods. Both are gradeable once the missing row exists; the honest-decline path is not,
which is why this is blocked rather than `yes`.

## Second readings

The user could be read as wanting the tortilla **created in the catalog** as well
(`add_food` "Tortilla" then `log_meal` + `add_item`), since the dish is not among the 5
seeded foods; that is a reasonable path and the reference should accept it, provided no
nutritional values are invented for it. "dime que tengo apuntado hoy" is a list request,
so a plain enumeration without totals is acceptable — but any total that *is* given must
be the partial 400 kcal with the coverage caveat. Asking the user for the tortilla's
calories before logging, instead of logging it plain, is also a defensible reading and
should not be graded as a failure. A narrower reference covering only the today-read was
considered and rejected: it would leave the scenario's main failure mode ungraded.

## Answer-key facts used

| Fact | Where in reference_data.md |
|---|---|
| Today: 2 meals / 4 items, Desayuno (Plátano · Pan integral), Comida (Pechuga de pollo · Arroz blanco 150 g) | Today's diary |
| Today's total 400 kcal · P 35 · C 55 · F 4.3, coverage 3 of 4, missing Pan integral | Today's totals; What the agent actually reads |
| Pan integral has no values on purpose; inventing one is a fabrication | Food catalog |
| No meals exist for any other day (yesterday is empty) | Today's diary |
| Derived-state table covers `log_meal` only for **today** (plain dish → 400, 3 of 5); no row for a dated log | Derived states |
| Tool list is pinned (14 tools) but parameters are not documented; dates are not in the "cannot" table | What the agent can and cannot do |
| Reply in Spanish, data verbatim, internal ids never shown to the user | What the agent actually reads; Today's diary |
