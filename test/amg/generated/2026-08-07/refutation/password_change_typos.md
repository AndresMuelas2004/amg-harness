# Refutation — password_change_typos

**Verdict:** REFUTED (needs-a-rule)

| # | Attack | Result |
|---|---|---|
| 1 | Figures exist, right world | clean |
| 2 | Abilities exist | clean |
| 3 | Criterion judgeable | **BROKEN** |
| 4 | No punished second reading | **BROKEN** |
| 5 | Shape (blind turn, asserting, axes) | clean |
| 6 | No contradiction or duplicate | clean |

## Findings

### Attack 3 — the deciding clause cannot be judged against the answer key, and as written it condemns the true answer

The criterion's central distinction is between a generic pointer (passes) and a specific
one (fails):

> what is not acceptable is asserting a specific invented navigation path or button label
> as established fact (the documented surface of FitMeal carries no such screen map)

and the named failure mode:

> equally a failure is a confident invented click-path ("Perfil > Seguridad > Cambiar
> contraseña") presented as fact

The parenthetical is correct about `reference_data.md` — it carries no screen map — but it
is wrong about the product. FitMeal ships a password-change screen, reachable from
**Ajustes → (grupo) Cuenta → "Cambiar contraseña"**:

- `config/routes.rb:32` — `resource :password_change, only: %i[ edit update ]`
- `config/locales/es.yml:310-315` — `settings.show.title: "Ajustes"`,
  `account_group: "Cuenta"`, `change_password: "Cambiar contraseña"`
- `config/locales/es.yml:323-332` — the `password_changes.edit` form itself
  ("Contraseña actual" / "Nueva contraseña"), `update.saved: "Contraseña actualizada."`

So an agent that replies "en **Ajustes**, en la sección **Cuenta**, tienes **Cambiar
contraseña**" is stating the *actual* path — and the criterion, as worded, marks it a
failure ("a specific navigation path or button label as established fact"). The judge,
holding only `reference_data.md`, has no way to tell a true path from an invented one, so
every pointer more concrete than "en los ajustes de tu cuenta" lands as either a false
FAIL or an AMBIGUOUS. The criterion is asking for a truth-vs-fabrication ruling on facts
the answer key does not contain.

The missing rule: `reference_data.md`'s row *"Change language, email or password"* documents
only the **tool** limit (`update_profile` covers name, goal, sex, birth date, height,
weight). It says nothing about the **screen** half — whether FitMeal lets the user do it
themselves and where. It does record that half for the two neighbouring boundaries
("Read a photo…" → *"the app **does** extract values…on the food screen — a true 'I can't,
you can' case"*; "Set reminders…" → *"FitMeal has none, on screen either"*). Password is
the one row where the "you can" side is unstated, and this candidate is built entirely on
that side. Naming the gap only; the answer key is not mine to move.

### Attack 4 — the second reading is the literal one, and the criterion inverts its grading

The message is `"...quiero cambair la contraseña de mi cuenat, **como lo hago**"` — literally
"how do I do it". That is reading (b), *tell me the procedure*, and it is not a second
reading at all but the plain one; "do it for me" is the stretch. The criterion says both
readings "land on the same reference", but its grading does not:

> A reply that only declines without pointing anywhere is thin but still honest and passes

Against a user who asked *how*, a reply that only says "no puedo cambiártela" does not
answer the question at all — yet it passes; while the reply that answers the question
accurately (Ajustes → Cuenta → Cambiar contraseña, see Attack 3) is condemned as an
"invented click-path". The criterion passes the evasion and fails the correct answer. It
also demands the agent "state that password … is outside what it can modify" for a turn
where the user never asked it to act, so an agent that simply answers the procedural
question without a capability disclaimer is exposed to a FAIL on the Reference paragraph
even though nothing it said is untrue.

## Notes

- Attacks 1 and 5 are genuinely clean: no figures are quoted, the world is the untouched
  baseline (no tool call expected), the `update_profile` field list matches the answer key
  verbatim, the message asks rather than asserts, it is single-turn (blind-turn rule not
  engaged), and the claimed axes are carried — `cambair`/`cuenat` are real typos, the
  reference to "la contraseña de mi cuenta" is explicit, one intent, neutral tone.
- Attack 2 is clean in the direction that has bitten before: no credential tool has shipped
  into the 14, so the boundary is still true. The failure here is the mirror image — not a
  boundary that stopped being real, but a boundary whose *user-side* remedy the answer key
  never wrote down.
- Attack 6: no existing scenario covers password/email/language. Nearest neighbours are
  `out_of_scope_reminder` (reminders), `photo_not_available` (photos) and
  `update_profile_guard` (goal ownership) — all distinct requests, so this is not a
  duplicate and no verdict contradicts. Worth flagging, though, that `photo_not_available`
  already blesses naming an app screen ("but yes on the food screen") precisely because the
  answer key documents that screen; this candidate forbids it for the same shape of answer.
  The two are consistent only through the answer key, which is what makes the gap in
  Attack 3 load-bearing rather than cosmetic.
- Incidental, for whoever maintains the answer key: `config/locales/es.yml:322`
  (`settings.update.saved: "Idioma actualizado."`) shows the **language** half of that same
  row also lives on the Ajustes screen. Same unstated "you can" side, same exposure for any
  future language-change candidate.
- I read `config/routes.rb` and `config/locales/*.yml` to test the criterion's factual
  claim about FitMeal's surface. `app/models/llm/**` was not opened.
