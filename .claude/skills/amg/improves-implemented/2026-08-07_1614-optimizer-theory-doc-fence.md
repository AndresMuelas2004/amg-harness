# Improvement — theory docs fenced from the optimizer

**Date:** 2026-08-07, 16:14 CEST
**Scope:** `.claude/skills/amg/SKILL.md` (role-table cell + the optimizer-surface
paragraph), `.claude/agents/amg-optimizador.md` (reading list +1 entry, hard rule 2
amended), `test/amg/architecture.md` (subagent tool claim corrected)
**Status:** implemented, CI green (393 tests / 1208 assertions, rubocop 183 files clean,
brakeman 0 warnings). **Not exercised** — no optimizer cycle has run since
**Branch:** `amg-harness`; nothing committed at the time of writing — a commit+push
follows in the same session, on the developer's order
**Comes from:** a hard audit of the harness ordered by the developer (this session).
Each finding was verified before fixing by an independent subagent instructed to refute
it; both survived.

## The problem

The two documents that govern the optimization flow contradicted each other on what the
optimizer may edit.

`SKILL.md` declared:

> The optimizer touches the agent (prompt, tool description, presenter, **theory doc**)
> and nothing else — and only in loop mode, where its invocation orders it to apply.

`amg-optimizador.md`, hard rule 2 — an exhaustive list — declared:

> The main proposal must land in `base.md`, `instructions.rb`, a tool description or a
> presenter.

A grep for `theory` over the agent file returned **zero** matches: not in rule 2, not in
its reading list, and no row for `app/content/theory/` in the impact table the agent is
told to follow (`architecture.md`, "Files to change during optimization"). So the skill
promised a surface the subagent's own contract made unreachable — and could not even
read: `reference_data.md` §Theory orders every reader to *"check any figure against the
file, never against memory or against this summary"*, the judge holds
`app/content/theory/` in its whitelist for exactly that, and the optimizer did not.

The contradiction was not hypothetical. The failure class it bites on exists in the
record: on 2026-08-06 the change that closed the band lottery (`theory-bands`) was
`app/content/theory/cut.es.md`, after the previous row diagnosed *"the residual is a
source gap (theory doc / profile), not another prompt sentence"* (`change_log.md`).
Under the contracts as written, an autonomous loop hitting that class again would burn
cycles on `base.md` — the exact sterile-repetition pattern the 2026-08-07 axis index was
built to end — because its optimizer could neither propose the real lever nor open the
document to see it.

Same audit, second finding (minor): `architecture.md` §"Subagents never execute
anything" claimed both subagents *"hold `Read, Grep, Glob, Write` and no shell"* —
stale since the applying role added `Edit` to `amg-optimizador`'s frontmatter. A future
session reasoning about loop safety from that sentence would conclude the optimizer
cannot apply anything even when ordered to.

## What was implemented

1. **`SKILL.md`, the surface paragraph.** "theory doc" removed from the list, and the
   fence stated with its reason and its route:

   > The theory docs are the one agent surface it reads but never edits: the judge
   > verifies advice against them, so editing them could move the bar instead of the
   > agent. When the document itself is the gap — the 2026-08-06 band-lottery fix was
   > one — the optimizer says so in `Notes` and the developer makes the change.

2. **`SKILL.md`, the role table.** The optimizer's *Sees* cell now carries
   "+ the theory docs (read, never propose)", so the table and the paragraph agree.

3. **`amg-optimizador.md`, reading list.** New entry granting read access to
   `app/content/theory/` — for checking a figure the trace's 1500-char truncation cuts
   off — with the fence stated at the point of use: *"Read them, never target them: they
   are the judge's ground truth for advice … If the document itself is the gap, write it
   in `Notes` for the developer — the same route as a harness bug."*

4. **`amg-optimizador.md`, hard rule 2.** The exclusion repeated where the target is
   chosen: *"A theory document is not a target either, for a different reason: the judge
   verifies advice against it, so editing it moves the bar (see the reading list) — a
   source gap there goes to `Notes` too."*

5. **`architecture.md`, tool claim.** Now: *"`amg-juez` holds `Read, Grep, Glob,
   Write`; `amg-optimizador` those plus `Edit` — the minimum the autonomous loop needs
   when it orders it to apply its own proposal. Neither holds a shell, on purpose."*

## Decisions taken, and what was rejected

**1. Resolved toward "not the optimizer's surface", not toward granting it.** *Rejected:
adding theory docs to rule 2 and the impact table, honouring the skill's sentence as
written.* The theory docs are simultaneously agent surface (`read_theory` serves them to
the user) and the judge's ground truth for advice (`reference_data.md`: "The document is
the truth"; the judge whitelists the directory to verify figures). In loop mode nobody
reviews between iterations, so a role that must make scenarios pass and can edit the
document scenarios are graded against can go green by moving the bar — the exact failure
class hard rule 3 exists to prevent, and `reference_data_test.rb`'s anchors pin phrases,
not substance. The precedent does not argue the other way: the `cut.es.md` row never
says the optimizer applied it, and the only row that records an optimizer apply says so
explicitly ("Applied by the optimizer itself").

**2. Read access granted.** *Rejected: leaving the theory docs out of the reading list
too.* The answer key orders figures checked against the file; the trace truncates
`read_theory`'s result at 1500 chars; a `theory-grounding` diagnosis without the full
document is a guess. Reading cannot move the bar — rules 2 and the new entry both route
a document gap to `Notes`.

**3. The fence stated twice in the agent file, not once.** *Rejected: reading-list entry
only.* In loop mode rule 2 is the gate at the moment the target is chosen with `Edit` in
hand; a lock that lives only in the reading list sits far from the decision. Same
pattern the harness already validated the hard way: "the scope fact finally landed where
the model decides" (`change_log.md`, 2026-08-06).

**4. `improves-implemented/CLAUDE.md` line 19 untouched.** Its "The agent — `base.md`, a
tool description, a presenter, a theory doc" classifies **ledgers** — a measured theory
change goes to `change_log.md`, which the `cut.es.md` row proves — not the optimizer's
surface. Correct as written.

**5. One record for both findings.** Same audit, same nature (contract coherence), and
the `architecture.md` fix is too small to justify sections of its own — the directory's
own rule for that case.

**6. The pending `amg-juez.md` §6 observation stays pending.** The 2026-08-07_1427
record's decision 10 deliberately left that sentence as-is; this change was not asked to
relitigate it and does not.

## What it does not do

- **It does not give the autonomous loop a way to fix a theory-doc gap by itself.** When
  the only lever is the document, the loop cannot close the failure: the optimizer flags
  it in `Notes` and the change waits for the developer. That stall is the designed
  outcome, not an oversight — but it is a stall, and the loop has no automated escalation
  for it.
- **The fence is instruction, not structure.** The optimizer keeps `Edit` in every mode;
  nothing technical stops a disobedient edit to `app/content/theory/`. Same defence
  class as "silence is not permission".
- **Not exercised.** No optimizer cycle has run since; the next `theory-*` failure is
  the first real test of whether the `Notes` route is taken.
- **It measures nothing about the agent.** Zero LLM calls; nothing under
  `app/models/llm/**` touched, so the provenance digest is unmoved and diagnostics
  before/after stay comparable.

## Verification

Coherence, checked mechanically after the edits: `theory` now matches in
`amg-optimizador.md` (reading list + rule 2, previously zero); the old
"presenter, theory doc)" wording is gone from `SKILL.md`; `architecture.md` names
`Edit`. The audit's finding was confirmed pre-fix by an independent subagent told to
refute it (it found no reconciling text in either file, and verified the `cut.es.md`
precedent row).

**CI** — markdown and agent prose only, run to anchor the Status line:

```
PARALLEL_WORKERS=1 ruby bin/rails test   393 runs, 1208 assertions, 0 failures
ruby bin/rubocop                         183 files inspected, no offenses detected
ruby bin/brakeman -q                     0 security warnings
```
