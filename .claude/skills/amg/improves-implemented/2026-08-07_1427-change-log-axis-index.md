# Improvement — the change log as an index (axis + symptom)

**Date:** 2026-08-07, 14:27 CEST
**Scope:** `test/amg/results/change_log.md` (header rewritten, one column added, 29 rows
refiled), `.claude/agents/amg-optimizador.md` (hard rule 6 rewritten, reading list
amended), `.claude/skills/amg/SKILL.md` (five points)
**Status:** implemented, CI green (393 tests / 1208 assertions, rubocop 183 files clean,
brakeman 0 warnings). **Not exercised** — no optimizer cycle has run since, see "What it
does not do"
**Branch:** `amg-harness`. The first half (axis index) is committed and pushed as
`0c11f5a`; the symptom rule and the five refiled rows are uncommitted — the developer
decides
**Comes from:** `.workbench/estudios/amg-memoria-del-optimizador.md`, whose option C is
implemented here and whose priority order is **reversed** — see Decisions 2 and 3

## The problem

The optimizer diagnoses **one failure isolated in time**. Every invocation is a fresh
context: it receives this run's failures and little else. That isolation is deliberate —
it is what keeps its diagnosis independent — and the price is that nothing stops it
proposing the fourth variation of a path already proved sterile three times.

It was not disobedience. The optimizer already received `change_log.md`, its hard rule 6
already ordered it to consult the log and declare resemblance, and it complied verifiably
(*"Change log check: no row in `change_log.md` targets the id rule… This is attempt 1 on
this axis"*). The mechanism existed and was honoured.

It failed anyway. On 2026-08-06 the autonomous loop ran `edit_meal_retype` **seven
consecutive times**, failing identically each time — an internal id shown to the user
(*"La entrada «Comida» (entry 517)…"*). Six changes were spent:

| # | Change | Where | Result |
|---|---|---|---|
| 1 | Ids bullet extended | `base.md` prose | fixed two siblings, **not this** |
| 2 | Ids bullet rewritten whole | `base.md` prose | no effect |
| 3 | New bullet ordering the turn | `base.md` prose | no effect → reverted |
| 4 | `list_day` declares what its ids are for | tool description | no effect |
| 5 | Own reasoning off-limits as reply copy | `base.md` prose | no effect |
| 6 | **`Presenters::MealEntry.line` reshaped** | **presenter** | **PASS**, first try |

Cycles 2-5 attacked one axis with the log in front of them. What broke the deadlock was
not the history: it was the orchestrator reading the trace by hand and handing the next
cycle the observation *"prose is exhausted, five attempts, look at other rows of the
impact table"*.

**Why the log could not answer.** It recorded the **change**, not the **symptom**. "Ids
bullet extended" and "New bullet ordering the turn" do not resemble each other textually,
though they attack the same failure. Recognising them as one attempt required reading 26
rows of dense prose and inferring the relation — a retrieval task the optimizer redid from
zero on every invocation.

A redundant cycle is not cheap: one subagent invocation (~40-70k tokens), a run of real
paid LLM calls, a judge invocation, and the orchestrator's wall-clock. Four wasted in one
day, and the retrieval gets harder as rows accumulate.

## What was implemented

**1 · One column, in second position.** `Date | Axis | Change | File | …`. `Axis` is the
symptom the change set out to attack, from a **closed vocabulary of 12** defined in the
log's own header (`id-leak`, `destructive-scope`, `theory-bands`, `theory-economy`,
`theory-grounding`, `snapshot-rule`, `quantity-honesty`, `partial-totals`,
`capability-scope`, `claim-without-acting`, `user-wording`, `output-format`). `—` is
valid and honest for rows that attack no symptom.

**2 · All 29 existing rows refiled**, not just future ones. 23 carry an axis, 6 carry `—`
(three Phase-5 feature batches, three measurement runs). Distribution: `id-leak` 6,
`destructive-scope` 5, `theory-bands` 3, and 2 each for `snapshot-rule`,
`quantity-honesty`, `capability-scope` and `claim-without-acting`.

**3 · Seven writing rules in the header**, each closing a specific hole: the axis is the
symptom *attacked* (not everything touched); several axes allowed; `—` is valid; **name
every scenario id**; a new axis is a decision, not a typo; the orchestrator writes the
row; and **`Change` opens by naming what failed**.

**4 · The one row invisible to the cheapest search.** A row read
`5 (the full failing set of the 2026-08-06_104018 run)` and now names its five ids. It was
the only `id-leak` row a grep for `edit_meal_retype` would have missed — the other five
already carried the id, which is the finding behind the "name every scenario id" rule.

**5 · Five rows gained an explicit symptom.** The rows whose failure was not recoverable
from the cell now open with the observation: the unrecorded-amounts row (*"stated a count
read off a single diary line that recorded no quantity"*), the photos-parity row (*"answered
«No puedo ver fotos ni imágenes» and stopped there"*), the two `destructive-scope`
attempts on *"quita el arroz"*, and the first ids row.

**6 · Hard rule 6 rewritten.** From *"consult the log and declare resemblance"* to: name
the axis, filter by it, report **which file each previous attempt touched** and what it
did, grep the log for the failing scenario ids, **check each row's recorded symptom
against the one in front of you**, and only then declare resemblance. Making it report the
file per attempt is what makes it build the layer×outcome table itself — which is what a
`Layer` column would have supplied (Decision 2).

**7 · Two anti-anchoring locks.** In the agent file: *"the axis is yours to name; if one
reaches you in the invocation, treat it as the orchestrator's hypothesis."* In `SKILL.md`,
beside the literal invocation template: **never add the axis to that message** — hand it
facts it cannot reach, never the frame to read them in.

**8 · `SKILL.md` in five places:** the map, step 6 of Optimization mode (where the row is
written, now carrying the asymmetric failure mode explicitly), the autonomous loop's
"three things it does not excuse", the two-cycle rule of §4.2 (which now points at the
`Axis` column instead of asking the orchestrator to remember the count), and the
invocation lock above.

## Decisions taken, and what was rejected

**1. An index, not more history.** *Rejected: handing the optimizer the previous
`proposals/*.md`.* They are the richest material that exists — root cause, literal
before/after, the queue of discarded ideas — and that is exactly the problem. Cycles 2-5
inherited the frame *"this is a problem about id rules"* **without reading any prior
proposal**; giving them to read reinforces that frame rather than breaking it. What cycle 5
needed was not cycle 4's reasoning but the dry fact that cycles 2, 3 and 4 moved nothing.
The agent file's own blind list already forbids "the orchestrator's prior hypothesis", and
a previous proposal is precisely that, written by an earlier instance of the same role.
Secondary: ~150 lines per proposal is more context than the rest of the invocation
combined, and it does not scale past a dozen.

**2. `Layer` rejected — it is redundant with `File`.** The study ranked it *first* of the
three pieces. It is the one that earns least: the layer **is the directory**
(`prompts/base.md`, `tools/list_day.rb`, `presenters/meal_entry.rb`). The study's claim
that the datum "is not filterable" mistakes which datum was missing: the layer always was
readable, the **symptom** was not. Filtering by layer without an axis returns 15 unrelated
`base.md` rows — noise. With the axis, the layer reads at a glance across 5-6 rows in a
column that already existed. And the table already carries paragraph-length cells; three
more columns would have made it unreadable.

**3. `Proposal` rejected — the link points at gitignored files.** `test/amg/.gitignore:5`
ignores `results/proposals/`, and `architecture.md` states it as doctrine: *"ephemeral,
gitignored — the outcome is recorded in the change log."* Linking them meant reversing that
policy and committing ~150 lines of scaffolding per cycle. Worse, a link to a file that may
not exist is worse than none: the reader opens it, the `Read` fails, and the conclusion is
that nothing was there. The study called this piece "conceptually zero cost"; it is not.
*Chosen instead: distil into the row* — which is what made rule 7 (Decision 8) necessary.

**4. Several axes per row.** *Rejected: exactly one, mandatory.* Forcing a single axis is
what produces bad classifications — the 2026-07-27 batch row attacks three symptoms at
once. The filter is a substring grep, so permitting several costs nothing.

**5. The vocabulary lives in the log's own header.** *Rejected: `SKILL.md`, and the agent
file.* The optimizer never reads the skill — it receives only the paths its invocation
names. The log header is the single artifact **both** roles open: the orchestrator to write
a row, the optimizer to filter one.

**6. The orchestrator assigns the axis; the optimizer names its own.** Two different acts.
The orchestrator files the row (it holds the whole cycle and has no stake in how its work
is filed); the optimizer classifies the failure in front of it, from the evidence, and is
told to discard any axis that reaches it. Handing it one would reintroduce option B through
the back door.

**7. The symptom is an observation, never a conclusion.** *"The agent stated a count read
off a single diary line"* is a fact verifiable in the trace; *"the cause is that the format
omits the absent quantity"* is someone else's reasoning. This is the same line `SKILL.md`
§4.2 already draws between handing over an observation and handing over a conclusion, and
it is what keeps rule 7 from being option B in miniature.

**8. Rule 7 exists because of a fault only found after implementing.** The change log's
`Diagnostic` column is **useless to the optimizer**: `results/diagnostics/` is not in its
reading list, no path to one reaches it in the invocation, and opening one would load ~90%
PASS blocks — material its own blind list forbids — plus that cycle's `Issues` and
`Recommendations`, i.e. option B. The column is for the orchestrator and for future
sessions, and it is not a route by which the optimizer can recover a past symptom. With
18 of 29 rows pointing only at gitignored `verdicts/`, the cell is the only permanent
record for most of the log.

**9. Only five rows gained an explicit symptom, not 23.** The other 18 already state their
failure somewhere in `Change` or `Result` (*"the agent had invented the opposite rule when
the echo was silent"*, the verbatim leaks, and so on). *Rejected: rewriting them all so
they open with it* — the information is already recoverable; reordering prose would be
touching for the sake of touching.

**10. `amg-juez.md` left alone.** Its §6 claims *"your fragment is the only permanent copy
of what the agent said"*, which is false: `verdicts/` is gitignored and survives only
inside a diagnostic, of which the mini-cycles produce none. *Rejected: correcting it here*
— the sentence's function is to make the judge copy verbatim without summarising, and that
function is served. Recorded as an observation for whoever touches that file next.

**11. No CI guard on the taxonomy.** *Rejected: a test asserting every used axis is
declared.* Two greps verify it in ten seconds (see Verification) and 29 rows do not justify
a permanent fixture. Revisit if the log passes ~100 rows.

## What it does not do

- **It does not produce new diagnoses.** This is the study's §4.2 and it bounds what the
  change can be judged on: it saves the optimizer from repeating a dead path, it does not
  tell it which one is alive. The signal that unblocked `edit_meal_retype` — *"the final
  reply is clean; the id appears only in the pre-tool-call preamble"* — is a property of
  the **present** evidence and no history could have carried it. If anyone measures "did
  cycles-to-fix go down?", only the repetition half is in scope.
- **It has not been exercised.** No optimizer cycle has run since. The rules are verified
  by reading, not by running; the next real invocation is the first test of whether it
  filters as intended.
- **A misfiled row is still a silent failure, and now a confident one.** The failure mode
  is asymmetric: the optimizer does not find nothing, it finds a subset and treats it as
  the whole. Rules 1, 3 and 5 of the header exist to prevent it; none of them is enforced.
- **The symmetric error is new.** An axis can now look spent for a failure it never fought.
  Rule 6's symptom check is the mitigation, and it depends entirely on rows honouring
  rule 7.
- **It does not recover lost symptoms.** The mini-cycles' verdicts are gone. The five rows
  refiled here were reconstructed from committed diagnostics and from neighbouring rows;
  had they not been recoverable, the honest outcome would have been to leave them silent.
- **It measures nothing about the agent.** Zero LLM calls, no scenario, reference or
  answer-key fact touched.

## Verification

Three mechanical checks over the finished file:

```
Filas: 29
8 columnas todas: OK                       (no row broken by the inserted column)
Vocabulario coherente (12 ejes): OK        (no orphan axis, none used outside the header)
```

The query that motivated the work, run against the result — what cycle 5 could not ask:

```
2026-08-06   prompts/base.md            5 FAIL → 2 FAIL. second_meal_reference and edit_m
2026-08-06   prompts/base.md            No effect on the target: 4th consecutive leak, "(ent
2026-08-06   prompts/base.md            No effect: 5th consecutive leak, preamble unchanged
2026-08-06   tools/list_day.rb          No effect on the target: 6th consecutive leak ("(ent
2026-08-06   prompts/base.md            No effect: 7th consecutive leak ("(entry 523)"). Ver
2026-08-06   presenters/meal_entry.rb   **FAIL → PASS at the eighth measurement**, and the w
```

**CI**

```
PARALLEL_WORKERS=1 ruby bin/rails test   393 runs, 1208 assertions, 0 failures
ruby bin/rubocop                         183 files inspected, no offenses detected
ruby bin/brakeman -q                     0 security warnings
```

393 is the pre-change count: all three files are markdown and agent prose, which no
assertion reaches. `PARALLEL_WORKERS=1` remains necessary on this machine (`fork()`).

The provenance digest is **unmoved**: nothing under `app/models/llm/**` was touched, so
diagnostics written before and after this change stay comparable.
