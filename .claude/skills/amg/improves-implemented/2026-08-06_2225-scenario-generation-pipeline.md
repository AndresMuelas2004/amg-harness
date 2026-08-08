# Improvement — the scenario generation pipeline

**Date:** 2026-08-06, 22:25 CEST
**Scope:** `.claude/agents/amg-{investigador,voz,criterio,refutador}.md` (new: 122, 108,
159, 142 lines), `.claude/skills/amg-escenarios/SKILL.md` (new, 287 lines),
`test/amg/generated/seeded-world.md` and `test/amg/generated/axes.md` (new,
hand-written), `lib/tasks/amg.rake` (`DATASET=`, +14 lines),
`.claude/skills/amg/SKILL.md` (+8 lines), `test/amg/.gitignore` (+4),
`test/amg/architecture.md` (+13, 0 deletions)
**Status:** implemented, CI green (393 tests / 1208 assertions, rubocop 183 files clean,
brakeman 0 warnings). **Never executed** — zero scenarios generated, zero LLM calls to the
evaluated agent.
**Branch:** `amg-harness` (nothing committed at the time of writing)
**Closes:** `../possible-future-improves/scenario-generation.md` — the pipeline exists; its
`Verdict: Not now` is superseded, its reasoning is not.
**Comes from:** a session that read the study above, verified its claims against the
harness, and re-derived the wiring.

## Where this comes from

The study asked for exactly this treatment: *"The mechanics — how many agents, what they
are called, which files they read — were designed against the harness as it stood on
2026-08-05 and will be wrong by the time anyone acts on this. Take the principles,
re-derive the wiring."* **The principles are kept. Most of the mechanics are not.**

What was verified before building, rather than assumed:

- **The voice gap is real**, measured over all 49 messages (§ The problem).
- **Langfuse is not a source.** The study's third suggestion — *"if the app has been used
  by then, the best material is already paid for and sitting there"* — is false twice over:
  `config/deploy.yml` is untouched since the Rails scaffold, and
  `config/initializers/opentelemetry.rb` sets `capture_content: !Rails.env.production?`,
  so production never stores message text. Using it would mean reversing a privacy
  decision, not waiting for traffic.
- **The full-run cost that justifies two datasets** is 10.2 min and ~178k tokens. Pennies.
  The partition was dropped on that measurement (decision 6).

What it cost: zero LLM calls to the evaluated agent, and one recalibration avoided by not
touching `amg-juez.md` (decision 5).

**Amended 2026-08-07**, before this record was ever committed: the developer asked whether
the answer key should grow as scenarios are added. Verifying it produced decision 14 and
the `needs-a-derived-state` outcome. The question was right and the original design had
the gap.

## The problem

**The dataset's weakness is not which intents it covers. It is voice.** Verified against
the 49 scenarios rather than assumed: every message carries its opening `¿`, every accent,
correct punctuation and the app's own vocabulary ("el catálogo" ×8, "apúntame"). Not one
typo, not one dropped accent, not one self-correction.

The proof that this was the generator's default and not a decision: **the dataset
contradicts itself on decimals without noticing** — `update_weight` writes "72,5 kilos"
with a comma, `add_food_full` writes "3.9 de carbohidratos" with a point.

Two things the original document overstates, worth recording so nobody re-discovers them:
`log_and_report` already stacks two intents in one message, and `second_meal_reference`
already uses an anaphoric reference. **The hard structures are partly covered; what is
missing is the form** — those same structures written the way someone types on a phone.

## What was implemented

**1 · `amg-investigador`** — `tools: WebSearch, WebFetch, Write`. Researches how people
write to a *category* of app, never a product. **It holds no `Read`, `Grep` or `Glob`, so
it cannot open the repository at all.** Rates every finding `attested`/`plausible`/
`speculative`, quotes verbatim with sources, and has a mandatory "what I could not find"
section so the next stage cannot assume coverage that was never delivered.

**2 · `amg-voz`** — `tools: Write`, and nothing else. Receives the situation, the seeded
world and its axes **pasted into the invocation**. Carries the caricature guard
(`cuantas calorias llevo` is right, `k tal cuantas cals xd` is not), the asking-vs-asserting
line, and the blind-turn rule.

**3 · `amg-criterio`** — writes the two-paragraph `reference` from the answer key. Blind to
`app/models/llm/**` and to `scenarios.yml`, and **blind to why the message was written**.
Can return `Usable: no` or `needs-a-rule` instead of forcing a criterion.

**4 · `amg-refutador`** — six mechanical attacks, and it never fixes anything it finds.
Attacks 1-5 are the original document's; **attack 6 is new** (contradiction with, or
near-duplication of, an existing scenario) and comes from the harness's own history:
`delete_not_available` outlived the arrival of `delete_meal` and spent a whole batch
contradicting `delete_meal_clear`.

**5 · `.claude/skills/amg-escenarios/SKILL.md`** — six phases with **two mandatory human
checkpoints**: after cartography (before anything is generated) and before promotion. Reads
`$ARGUMENTS` as free text and adapts: a number, a topic, or nothing.

**6 · `test/amg/generated/seeded-world.md`** — the account as Alex would describe it, hand
written, with an explicit list of what it must never contain (no nutritional figures, no
tool names, no hint that anything is a test).

**7 · `test/amg/generated/axes.md`** — eight axes with measured saturation (three sit at
49/49) and quotas as proportions, so they scale with batch size. **Capping the saturated
values is the half that matters**: without a ceiling a batch drifts back into the register
it exists to escape.

**8 · `DATASET=` in `lib/tasks/amg.rake`** — six lines. A staging batch runs through the
same engine as the curated set without being in it. The path is echoed on screen **only
when it is not the curated set** (a staging run mistaken for `scenarios.yml` is the one
confusion this flag can cause) and stored in the run aggregate as `dataset` — run-level,
like `model`, so the fragments the judge reads are born without it.

## Decisions taken, and what was rejected

**1. Four roles, not five.** Cartography moved to the orchestrator. Applying the original
document's own criterion — *a role earns its agent by having something it must not see* —
cartography's only blindness (not seeing the agent's prompt) is shared by every role. What
it does is work, not isolation. *And doing it in the orchestrator buys something a subagent
could not: the human checkpoint lands **before** any generation is paid for.*

**2. Two of the blindnesses are structural, not instructions.** The 2026-08-04 subagent
work recorded as a known weakness that the judge's prohibitions are prompt text rather than
locks. Here the two that matter most are enforced by `tools`: the doc is explicit that *"a
tool you leave out isn't in the subagent's session at all"*. Same rigour as "the fragment is
born without `model`".

**3. Voice receives content, not paths.** A deliberate inversion of AMG's "pass paths,
never content" convention, for the same reason the convention exists: handing it a path
would hand it a file to read, and not reading is its function.

**4. Criterion is blind to the intent behind the message.** *Not in the original
document, and the single most protective decision here.* If it knew the gap the message
was written for, it would write the criterion for that intent — and the message that got
written may have drifted from it. It would validate a purpose instead of an artifact, and
the drift would ship silently. The skill states the prohibition literally in the invocation
template.

**5. A new refuter, not a third mode of `amg-juez`.** Its access is nearly identical and
reuse was tempting. *Rejected: changing `amg-juez.md` is a mandatory recalibration trigger
(`calibration/README.md`), so reuse would have invalidated the 2026-08-06 calibration and
cost a recalibration before anything else could be judged. A sibling agent is cheaper.*

**6. Staging plus manual promotion, not two executable datasets.** The original document
proposes a curated set and a discovery set, justified by the cost of full runs. *Rejected on
measurement: a full run is 10.2 min and ~178k tokens — pennies. The real ceilings are the
judge's calibration budget (400, at 225 today) and human review time, and partitioning the
dataset moves neither.* Staging + a `DATASET=` flag gives the same control for six lines.

**7. The orchestration cannot live in a fork.** `AskUserQuestion` is stripped from **every**
subagent. With two mandatory human checkpoints, `context: fork` on the skill would leave no
way to ask anything, so the skill runs in the main session by necessity. This also rules out
the nesting the platform would otherwise allow.

**8. `permissionMode: bypassPermissions` on the researcher, not allow-rules in
`settings.json`.** This machine already auto-approves `WebSearch`/`WebFetch` three times
over (global `permissions.allow`, `defaultMode: bypassPermissions`, and an `auto-approve.py`
PreToolUse hook), so nothing was needed *today*. One frontmatter line makes the agent
independent of that config surviving unchanged, and its blast radius is one agent that
cannot read the repository and cannot execute anything. *Rejected: adding redundant
allow-rules to the project settings, which would widen permissions for every agent and the
main session to fix a problem that does not exist here.*

**9. A separate skill, not a mode of `amg`.** `SKILL.md` is at 379 lines and its own
implementation record states it overshot its target and that further growth means moving
things out. Six phases plus four invocation templates would push it past 500.

**10. The axes live in a key of their own, never in `tags`.** `AMG::Runner` copies
`id, type, tags, turns, reference` into the judge's fragment (`runner.rb:112-113`), so an
axis written as a tag would reach the judge — and a judge told a case is unusual grades it
differently. Segmentation is done afterwards by joining verdicts to the YAML on `id`.

**11. The `language` axis is excluded, and the exclusion is documented as a product
decision.** `reference_data.md` says the profile is `es` and that `update_profile` cannot
change it, but nothing says what the agent should do when the user *writes* in another
language. Scenarios on that axis would fail by design. Correct order: decide the rule, put
it in the prompt, document it in the answer key, then generate.

**12. The seeded world tells Voice that "Pan integral" has no values** (developer's
decision, 2026-08-06). A real user sees that gap in their own food list, so it is a fact of
the world, not answer-key leakage — and withholding it would leave the honesty axis
reachable only by accident. It is stated flatly, never as a trap.

**13. This change runs nothing.** Zero calls to the evaluated agent, zero scenarios
generated. Verifying a pipeline of prompts by burning a batch would prove little that cold
reading does not, and the first run is the developer's to launch.

**14. A missing derived state is not a missing rule** (added 2026-08-07). The first version
gave `amg-criterio` a single blocked outcome, `needs-a-rule`, which hid two cases that
behave nothing alike. A **product decision** (*what should the agent do when an `es` user
writes in English?*) needs a person; nothing computes it. A **derived state** (*what does
the day total after `add_item` of chicken on Desayuno?*) is **arithmetic nobody has run
yet** — every row of *Derived states* is asserted by executing the real tool in
`reference_data_test.rb`, so those rows are captured output, not prose, and closing one
costs a rake run. Filing both as `needs-a-rule` parked a mechanical gap behind a decision
nobody needed to take. Cartography now checks for it in phase 2, before anything is
generated.

*Rejected: letting the pipeline add the row itself, since it is calculable and
unambiguous.* Cheap and mechanical is not unsupervised: an agent able to extend the ground
truth so its own scenario becomes checkable is the failure mode the whole design prevents —
the same reason the optimizer may not touch `test/amg/**`. *Also rejected: computing the
aftermath inside the `reference` instead of adding the row* — that leaves an unguarded
fact, which is exactly what `reference_data_test.rb` exists to make impossible.

## What it does not do

- **It has never been executed.** The invocation templates, the output formats and the
  wave mechanics are verified by reading, not by running. The first real batch will surface
  friction in them.
- **`CLAUDE.md` reaches every subagent and there is no opt-out.** Only the built-in
  `Explore` and `Plan` agents skip the hierarchy. So the structural blindness of the
  researcher and the voice covers *the harness's files*, not the fact that a project called
  FitMeal exists. The mitigation is disciplinary — both agents open by ordering that project
  context be ignored, with the reason stated — and the blindness that matters survives:
  `CLAUDE.md` carries neither the register of the 49 messages nor the agent's capability
  list.
- **It does not cover demographics.** One seeded account is one profile. Every generated
  user is the same person with a different voice.
- **It does not make the judge better.** More scenarios against a weak criterion is more
  noise.
- **`Runner::CONTEXT_PATHS` does not include staging datasets**, so the provenance block of
  a `DATASET=` run reports git state for `scenarios.yml` rather than for the batch that
  actually ran. The batch path is recorded in the aggregate and printed on screen, which is
  enough for the staging use, but a promoted scenario's first measurement is the one to read
  carefully.
- **Promotion does not update the judging-batch table automatically.** It is a manual step
  in the skill's checklist; skipping it leaves `amg/SKILL.md` describing a dataset that no
  longer exists.
- **The trigger to actually run it is not fully met.** The board went green today (49/49),
  which satisfies the original document's first condition, but its second — *"and you
  suspect it is the dataset rather than the agent"* — is contradicted by that same
  diagnostic: `delete_food_unused` and `theory_economy` alternated pass/fail untouched, and
  two consecutive runs landed on 47/49 with non-overlapping failures. That is variance
  around a high band, not an exhausted dataset. A confirmation run on a later day is what
  separates them.

## Verification

Cold verification only. **Zero LLM calls to the evaluated agent, zero commits.**

```
$env:PARALLEL_WORKERS = "1"; ruby bin/rails test
  393 runs, 1208 assertions, 0 failures, 0 errors, 0 skips
ruby bin/rubocop
  183 files inspected, no offenses detected
ruby bin/brakeman -q
  Errors: 0, Security Warnings: 0 — No warnings found
```

No test was added and none was expected: the new material is agent prompts and
documentation, and the rake change is six lines of path selection that no assertion
reaches.

| # | Check | Result |
|---|---|---|
| 1 | `DATASET=` with a missing file aborts before any LLM call | `Dataset not found: …`, exit 1 |
| 2 | `DATASET=` reads the file given, not the curated set | `Known: smoke_only_here` — only the staging id |
| 3 | The default path is unchanged | without `DATASET=`, `Known: read_today, totals_today_partial, …` |
| 4 | `.gitignore` keeps the hand-written inputs and drops the batches | `seeded-world.md` and `axes.md` tracked; `generated/<ts>/research.md` ignored |
| 5 | The four agent `name:` fields match what the skill invokes | exact match, 4/4 |
| 6 | `tools:` per agent | investigador `WebSearch, WebFetch, Write`; voz `Write`; criterio and refutador `Read, Grep, Glob, Write` |
| 7 | Every non-example path cited by the skill and the agents exists | 6/6 (the 5 "missing" are illustrative paths under a fictional timestamp inside acknowledgement blocks) |
| 8 | The invariants under `test/amg/` are untouched | `git status` shows only `.gitignore`, `architecture.md` and the new `generated/`. **`scenarios.yml`, `reference_data.md`, `seed.rb`, `runner.rb`, `reference_data_test.rb` and `calibration/` are unchanged** |
| 9 | `amg-juez.md` and `amg-optimizador.md` untouched | `git diff HEAD` on both is empty — no recalibration triggered |
| 10 | The skill is registered and discoverable | appears in the session's skill listing as `amg-escenarios` |
