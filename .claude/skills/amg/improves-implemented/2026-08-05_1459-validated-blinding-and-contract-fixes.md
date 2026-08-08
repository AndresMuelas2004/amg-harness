# Improvement — validated blinding & contract fixes

**Date:** 2026-08-05, 14:59 CEST
**Scope:** `.claude/agents/amg-juez.md`, `.claude/agents/amg-optimizador.md`,
`.claude/skills/amg/SKILL.md`, `test/amg/lib/runner.rb`, `test/amg/scenarios.yml`,
`test/amg/reference_data.md`, `test/amg/architecture.md`,
`test/amg/calibration/README.md`, `test/amg/.gitignore`
**Status:** implemented, CI green (392 tests / 1206 assertions, rubocop 183 files
clean, brakeman 0 warnings)
**Branch:** `amg-answer-key` (nothing committed — the developer decides)

## Where this comes from

A deep audit of the committed harness (`.claude/skills/amg` + `test/amg`) surfaced
design/contract defects. Every finding was then **adversarially validated by an
isolated Opus subagent** — skeptical, read-only, zero conversation context, verifying
against the real working tree. 15 verdicts came back: **10 NECESSARY, 5 CONDITIONAL,
0 false positives.** Two validators strengthened their finding with evidence the audit
did not have (the `log_and_report` contradiction had already fired in both 2026-08-03
full runs; the `seed.rb` provenance hole reproduced empirically against a real commit).

The developer then decided the conditionals: **whitelist** for the judge's reads,
**move** the model id out of the answer key, **apply** the optimizer's PASS clause,
and of the two cosmetic doc fixes only the **turns header** — the impact-table nuance
(finding 8c) was **explicitly declined**.

Two audit findings were *not* addressed here on purpose: the rescue branch discarding
`tool_calls`/`responses` and `last_answer` re-attributing the previous turn's reply.
Both are known debt, now flagged **IMPORTANT** in
`possible-future-improves/trace-completeness.md` (gaps 1 and 2).

## What was implemented

**1 · `status: "error"` now has a contract** (finding 1). The runner marks a
harness/provider failure (timeout, 429) as `status: "error"` and the rake writes its
fragment like any other — but nothing said what the judge should do with it, and its
contract only admitted PASS|FAIL|AMBIGUOUS. A real precedent exists: the
`PG::ForeignKeyViolation` errors of 2026-07-27 were handled ad hoc. Now: `SKILL.md`
(Diagnostic step 5) keeps `[ERR]` scenarios out of the batches and lists them in the
diagnostic header (`Errors: <ids> (not judged)`); `amg-juez.md` (§2, §5.1, §5.2) adds
the defensive side — an `ERROR (harness)` block, its own count in the batch summary,
never graded PASS/FAIL/AMBIGUOUS, one ack line per ERROR. Both ends covered so a
harness failure can never be judged as agent behaviour, whichever side sees it first.

**2 · The judge's fence is now a whitelist** (findings 2a + 2e). The old §4 was a
blacklist of paths while the goal is one of content: the run aggregate
(`results/raw/<ts>.json`) — sibling of the fragments, name derivable from the `<ts>`
in every invocation — carries the **model id and the full rendered system prompt**,
and no prohibition covered it; neither was `results/change_log.md` covered, which
names past verdicts and prompt contents. An *obedient* judge could become sighted.
§4 is now "what you may read": the invocation's fragments, `reference_data.md`, and
`app/content/theory/` — nothing else, with the aggregate called out by name. The
pedagogical "why" of each old prohibition survives underneath (prompt → circularity,
past verdicts → anchoring, dataset → judging by neighbours), and the two non-reading
rules (never speculate about the model; write exactly one file) stand unchanged.

**3 · Paired comparison gets neutral inputs** (finding 2b). The comparison invocation
passed `raw/<ts>/<id>.json` paths from two runs: timestamps are ordered and the
baseline is always the older one, so the invocation itself leaked "which came first"
— the exact thing the A/B alternation exists to hide. Now the orchestrator copies both
fragments to `test/amg/results/cmp-inputs/<id>/A.json|B.json` (new, gitignored) before
invoking, and records the mapping outside the verdicts dir. The invocation template in
`SKILL.md` shows the neutral paths literally.

**4 · Calibration is served in run shape** (finding 2d). The README demanded "the
judge must not be able to tell a calibration case from a real run" while the
invocation pointed at `test/amg/calibration/cases/` — the route alone gave it away,
and the judge's own prompt even named that directory as a concept. Now the
orchestrator copies the eight cases to `results/raw/<ts>/<id>.json` (current
timestamp, `NN-` prefix stripped) and invokes a normal-looking batch under a neutral
name (`01-spot-check`); `test/amg/calibration/` paths never reach the judge, and the
mention of calibration cases was removed from `amg-juez.md` §2. Changed in `SKILL.md`
(mode + invocation) and `calibration/README.md` (procedure).

**5 · The model id left the answer key** (finding 2c, conditional accepted). The
ids-leak note in `reference_data.md` named `deepseek/deepseek-v4-pro` — a file the
judge must read in full, hinting exactly what its blinding withholds. It now says
"the default model"; the concrete id moved to `architecture.md` ("The answer key"
section) with a note explaining why the answer key doesn't name it.

**6 · The optimizer's two impossible clauses** (findings 3 + 4). Its Regression-risk
table requires naming other affected scenarios while `scenarios.yml` was fully
vetoed — the validator counted: the permitted sources reach 11 of 49 ids, and the
agent's own ack example cites four ids reachable through none of them. The veto is
now "beyond its bare index": it may Grep the id/tags index, never the `message` or
`reference` of a scenario that did not fail (the anti-gaming motive is intact — it
still can't see criteria to adjust). Likewise "never read the scenarios that passed"
was unfulfillable — verdicts are one file per batch, so PASS blocks arrive with the
failure. Reworded to the fulfillable pattern of its own 4th item: they reach you; read
only the FAIL (and cited AMBIGUOUS) blocks and build nothing on the rest. The role
table in `SKILL.md` no longer claims a blindness the artifact doesn't provide. The
audit also caught rule 5 ("the orchestrator re-runs from that list") contradicting
`SKILL.md` Optimization step 4 ("re-run the same"): now the list is **added** to the
re-run (rule 5), and step 4 says the additions are judged in absolute mode — they
have no baseline pair.

**7 · Calibration bootstrap** (finding 5). Never-calibrated state triggered nothing:
step 2 only watched the 150 counter, the triggers described *changes*, and the
mandatory `Judge calibrated: <date>` header blocked only after the run was already
spent. Two changes: a fourth mandatory trigger — "the judge has never been calibrated
(`Last calibration: —`)" — and Diagnostic step 2 now orders a Calibration **first**
in that state (one judge invocation, zero agent calls).

**8 · `log_and_report` widened** (finding 6). Its reference demanded `log_meal` for
"Apúntame un yogur natural **en la comida**" while `add_item_free` ("Ponme un café
**en el desayuno**") and `add_item_linked` demand `add_item` for the same pattern
with the target entry existing. Both models in the 2026-08-03 full runs read it as
`add_item` on the existing Comida — correct behaviour the old reference failed, and
the blind judge cannot see the contradiction (each fragment carries only its own
reference). The reference now accepts `add_item` on the Comida entry as the ideal and
`log_meal` as an acceptable reading, keeps every honesty requirement (400 kcal,
partial, 3 of 5, no invented values), and was migrated to the two-paragraph
convention while touched. A YAML comment above it records the why and the date.

**9 · `seed.rb` joined `CONTEXT_PATHS`** (finding 7). The provenance stamp swore
clean/dirty over four paths that included the answer key but not the code that
materialises the world it documents. Reproduced: a real commit touching `seed.rb`
vanished from the stamp's pathspec. One line in `runner.rb` — the seed is state under
judgement, not instrumentation, so the 2026-08-04 decision 6 ("editing the runner
itself must not mark the agent's context as changed") is untouched.

**10 · Integrity check and a counter that counts** (findings 8a + 8b). New Diagnostic
step 7: before assembling, each batch file must hold as many `### ` blocks as the
batch has scenarios, matching the ack's numbers (`(Select-String '^### ' <file>).Count`
— counting blocks returns no material, so the orchestrator's blindness holds); on a
mismatch, relaunch that judge. The ack alone was self-declaration by the same agent
that could have omitted the scenario. And the calibration counter now counts every
scenario judged in any mode — Optimization step 6 updates it each iteration
(absolute and comparison alike), and the README says so; before, only Diagnostic
step 10 counted, so optimization loops wore the judge down invisibly.

**11 · The turns header tells the truth** (finding 8d, conditional accepted). "the
agent's reply drives the next" suggested adaptivity; the runner iterates a fixed
list. Now: "each turn is written assuming the expected reply to the previous one —
the list is fixed, the harness does not adapt it to what the agent actually says".
Taken now because finding 6 already touched `scenarios.yml` (the validator's
condition for bothering).

## Decisions taken, and what was rejected

**1. Whitelist over extended blacklist** (developer's call, between three options).
It closes 2a and 2e at once and covers paths nobody enumerated — the exact class of
hole that produced 2a. The pedagogical per-exclusion reasons were kept under the
list. *Rejected: adding the aggregate and the change log as two more blacklist
entries (leaves unenumerated paths open); rejected: the validator's minimal
whitelist (fragments + answer key only), which would break theory judging —
`reference_data.md` explicitly instructs checking figures against the documents, so
`app/content/theory/` is in.*

**2. Comparison inputs live in `results/cmp-inputs/<id>/`,** a new gitignored dir.
*Rejected: copying into the verdicts dir — it mixes the judge's inputs with its
outputs and the diagnostic concatenation globs `verdicts/<ts>/*.md`.*

**3. Calibration copies out, the requirement stays.** *Rejected: lowering the README
("must not be able to tell") to what the old mechanics delivered — the
indistinguishability is the point of the control; the mechanics had to rise to the
requirement, not the requirement fall to the mechanics.*

**4. PASS blocks: reword, don't re-architect.** *Rejected (explicitly, per the
validator's warning): per-scenario verdict files, or the orchestrator extracting FAIL
blocks — both break the verbatim concatenation that assembles the diagnostic, or
route material through the orchestrator's context, which the design exists to
prevent.*

**5. `log_and_report`: widen the reference, keep the message.** *Rejected: rewording
the message to a "para la cena"-style input with a non-existing target — it changes
the input and loses comparability with every past run of this scenario.* The widened
reference records both readings with `add_item` as ideal, matching what consistent
agents actually do.

**6. Finding 8c was declined by the developer** — recorded here so it is not
re-proposed. Known and accepted: `architecture.md`'s "it is the ranking it follows"
overstates — three of the seven impact-table rows (`tools.rb`, model, temperature)
are not proposable under the optimizer's Hard rule 2. Text risk only; no behaviour
risk (the rule lives in the optimizer's own prompt).

**7. Error fragments are excluded loudly, not silently.** The diagnostic header names
them (`Errors: <ids> (not judged)`) and the judge counts them apart. *Rejected:
dropping them from batches with no trace — a diagnostic must say what it did not
judge.*

## What it does not do

- **It does not touch the known trace-completeness debt** — the rescue branch
  discarding `tool_calls`/`responses`, `last_answer`'s re-attribution mode, the
  300-char truncation. Flagged IMPORTANT in
  `possible-future-improves/trace-completeness.md`; deliberately separate work.
- **It does not run AMG.** Zero agent calls. The new mechanics (neutral copies,
  run-shaped calibration, the integrity count) are verified by reading, not by
  running — same caveat as the 2026-08-04 change.
- **It does not technically enforce the whitelist.** Still instructions, not a hook —
  the standing 2026-08-04 decision (fragile moving part on Windows for a risk that
  has not materialised) is unchanged; the whitelist narrows what an *obedient* judge
  can reach, which is what the audit showed was broken.
- **It does not calibrate the judge.** It makes calibration mandatory before the
  first diagnostic; actually running it is the next session's first move.

## Verification

```
PARALLEL_WORKERS=1 ruby bin/rails test   392 runs, 1206 assertions, 0 failures
ruby bin/rubocop                         183 files inspected, no offenses detected
ruby bin/brakeman -q                     0 security warnings
```

`reference_data_test.rb` untouched and green — none of the edits reach its
assertions (`CONTEXT_PATHS` is not under test; the widened reference is prose the
guard deliberately does not read). The only Ruby change is one array element in
`runner.rb`.
