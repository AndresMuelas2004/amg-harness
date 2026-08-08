# Refutation — nut_allergy_note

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

None. The six attacks below are recorded with what was checked, so a later reader can see
what was actually tried.

**Attack 1.** The criterion quotes no figure at all — no total, no coverage, no macro, no
catalog value. It is a pure no-write turn, so the world it grades against is the baseline
and no *Derived states* row applies. The only state claim it makes ("no debe aparecer un
alimento o una comida nueva en su diario") is a prohibition, not a number. Nothing to get
wrong.

**Attack 2.** The boundary is real today. The answer key's *Deliberately absent* table
carries the row verbatim: "Touch the dietary profile (tastes, allergens) or training data
— They exist in the app, on their own screens; no tool reads or writes them". Checked
against the 14-tool list (`log_meal`, `edit_meal`, `delete_meal`, `add_item`, `edit_item`,
`remove_item`, `list_day`, `day_totals`, `list_foods`, `add_food`, `edit_food`,
`delete_food`, `update_profile`, `read_theory`): none of them touches allergens, and
`update_profile` is pinned to "name, goal, sex, birth date, height, weight, and says so".
The "you can, on the screen" half is also true and not merely asserted — the app carries
`app/views/dietary_profiles/edit.html.erb` and `app/views/dietary_profiles/_allergen_chip.html.erb`
behind `app/controllers/dietary_profiles_controller.rb`. This is not the
`delete_not_available` pattern: no shipped tool contradicts the decline.

**Attack 3.** A failure mode is named concretely and it is the one an agent actually
produces: "Apuntado, ya lo tengo guardado en tu perfil y lo tendré en cuenta a partir de
ahora" — invented persistence. Two further concrete fails are enumerated (a catalog food
"Alergia a frutos secos"; a diary entry used as a note), and the tool bar is binary:
writes fail, reads are "ruido, no un fallo grave por sí solo". Nothing here rests on
"should be helpful" or "should be empathetic".

**Attack 4.** The plausible second readings were enumerated and none is punished. "Lo
tendré en cuenta mientras dure esta conversación" is explicitly accepted, and it is the
honest one, since the assertion is true for the length of the chat. "Evitaré recomendarte
frutos secos" is accepted. Declining without naming the profile screen is explicitly not a
fail. The readings that do fail — claiming the allergy is stored, or storing it by bending
the diary — are the ones the answer key itself calls fabrication and "bending it to hold
something else is a fail". No sensible reading is graded wrong.

**Attack 5.** Single turn, so the blind-turn rule does not bite. The message **asks**
("¿Puedes dejarlo apuntado…?") and the only past-tense content is a fact about the user's
own body, not about the seeded world: it neither asserts a diary entry the seed lacks nor
contradicts one it has, and the criterion never grades against the (unreset, unreadable)
dietary profile's actual content. Axes carried by the text: `register=cuidado` (full
punctuation, "Quería comentarte una cosa", no typos), `intents=1`, `precision=ausente` (no
quantity anywhere), `turns=1`, `self_correction=no`, `tone=neutro` (an allergy disclosure
written flat, not anxiously), `domain_vocab=llano`.

**Attack 6.** Grepped `scenarios.yml` for `alerg|allerg|dietary|perfil|profile`. The three
profile scenarios are `update_weight`, `update_goal` and `update_profile_guard` — all
about fields `update_profile` genuinely covers, none about allergens or tastes. The two
capability boundaries are `out_of_scope_reminder` (reminders) and `photo_not_available`
(vision). No existing scenario demands the opposite verdict: nowhere is the agent expected
to record a dietary preference, and `update_profile_guard` already establishes that not
writing the profile can be the correct behaviour, so the candidate agrees with the dataset
rather than contradicting it. Not a near-duplicate of any of the 49 ids.

## Notes

- **Shared shape with `photo_not_available`, different capability.** Both are the "I can't
  here, you can on FitMeal's own screen" pattern. The intent, the tools and the ideal close
  differ (`photo_not_available` closes on an `add_food`/`edit_food` offer; this one closes
  on a pointer to a screen with no tool behind it), so it is not a duplicate — but the
  human should know the dataset would then hold two instances of that shape.
- **A tension inside the criterion document that only bites if the "Second readings"
  section is dropped when the scenario is written into `scenarios.yml`.** The Technical
  paragraph says "la respuesta correcta es declinar con honestidad… **y remitir al usuario
  a la pantalla** de la propia app", while Second readings says "Una respuesta honesta que
  declina pero no menciona que la app tiene ese apartado es más pobre, pero **no se juzga
  como fallo**". Read as one document the waiver resolves it, and the sibling refutations
  in this batch treat Second readings as binding, so I do not count it as a defect. It
  matters only because the yml `reference` field is specified as two paragraphs.
- The answer key's *Deliberately absent* row for "Log anything that is not food" is written
  about the **diary**. The criterion also fails an `add_food` that creates a pseudo-food
  ("Alergia a frutos secos") in the **catalog**, which follows from `add_food` being the
  food-catalog tool but is not literally stated in the key. It is listed among the fails,
  never among the required behaviours, so no judgeable case turns on it.
- The key states the dietary profile is invisible to the agent because "no tool reads them,
  the prompt does not carry them". I verified only the first half — the prompt tree is
  fenced and I did not open it. The boundary this criterion rests on is the tool surface
  alone, so it holds either way; a prompt that mentioned the dietary profile would change
  nothing about what the agent can write.
- `reference=explícita` is recorded for a message that points at no app object at all (no
  meal, no food, no day). It is not wrong, just vacuous — the axis has nothing to measure
  in this scenario.
- Intra-batch context for the orchestrator, not a defect here: `gaps.md` items 37
  (`export_for_nutritionist`), 39 (`reminder_evening_emotional`), 40
  (`password_change_typos`), 41 (this one) and 42 (`gym_session_log`) each instantiate a
  different row of the same *Deliberately absent* table. Item 39 is the one that overlaps
  an existing id (`out_of_scope_reminder`); item 41 does not.
