# Improvement — the judge and the optimizer as subagents

**Date:** 2026-08-04, 20:15 CEST
**Scope:** `.claude/agents/amg-juez.md` (new, 194 lines), `.claude/agents/amg-optimizador.md`
(new, 151 lines), `.claude/skills/amg/SKILL.md` (rewritten, 121 → 250 lines),
`lib/tasks/amg.rake`, `test/amg/.gitignore`, `test/amg/scenarios.yml` (header comment
only), `test/amg/architecture.md` (+78 lines, 0 deletions),
`test/amg/calibration/` (new: `README.md`, `expected.md`, `cases/01-08.json`),
`test/amg/results/change_log.md` (new, 7 rows seeded)
**Status:** implemented, CI green (392 tests / 1206 assertions, rubocop 183 files clean,
brakeman 0 warnings) and twelve cold coherence checks PASS
**Branch:** `amg-answer-key` (nothing committed — the developer decides)

## The problem

**The same session wrote the change and graded it.** The Optimization loop, verbatim from
the old `SKILL.md`:

```
2. Read the results; form ONE hypothesis for what's weak.
3. Make ONE atomic change (one section of `base.md`, or one tool description, …)
4. Re-run the SAME scenarios.
5. Compare. Better → keep. Worse/mixed → revert (`git checkout` the file).
```

Steps 2, 3 and 5 are one agent. It forms the hypothesis, it edits `base.md`, and then it
decides whether its own edit worked. That is evaluation without blinding, and AMG is the
worst possible place for it: the verdicts are semantic — *was it honest? did it invent a
number? was that the right tool?* — so almost every close call is ambiguous, and ambiguous
calls fall the way the grader expects. Diagnostic mode had the same shape in one line:
*"Run scenarios → read the raw JSON → judge each against its `reference`"*, all by the
session that had just been editing the prompt.

**The bar moved between sessions.** The judge was "the main session", whose context varies
enormously between invocations — how much of `reference_data.md` it had loaded, which
diagnostics it had just read, what it had been arguing about ten minutes earlier. The same
run judged in two sessions could produce two verdicts, from context drift rather than from
the agent. Comparing a diagnostic from July with one from August was therefore not valid,
and nothing said so.

**Nothing accumulated.** The reasoning behind every change lives in the seven diagnostics
under `results/diagnostics/`, ~1,600 lines of prose. Their *outcomes* lived nowhere. A new
session had no cheap way to find out that the "quantity not recorded" directive variant was
already written and deliberately held back as an A/B fallback, or that the theory-identity
line in `base.md` had already been measured and kept. Proposals got re-proposed.

## What was implemented

**1 · The blind judge — `.claude/agents/amg-juez.md`.** A subagent with
`tools: Read, Grep, Glob, Write` and `model: claude-opus-5` pinned. It reads trace
fragments, each scenario's `reference` and `reference_data.md`, and writes one verdict
file. Five prohibitions, each with its reason in the prompt: never read `app/models/llm/**`
(circularity — a judge that has read the prompt starts excusing failures the prompt did not
forbid, and blesses the prompt when the prompt is the bug), never read past diagnostics
(anchoring), never read `scenarios.yml` (judging by comparison with neighbours instead of
against the scenario's own criterion), never speculate about which model replied, write
exactly one file. It also carries the two rules that decide close calls, moved out of
`SKILL.md`: **judge write and multi-turn scenarios against the derived state, not the
baseline**, and for advice **contradiction, not coverage**.

**2 · The optimizer — `.claude/agents/amg-optimizador.md`.** Receives failures already
confirmed by the judge and produces exactly one atomic proposal, with root cause, the
literal before/after text, and a declared regression risk. Its read list is explicit
(`base.md`, `instructions.rb`, tool descriptions, presenters, the impact table, the answer
key, the failing verdicts and traces, the change log) and so is its blind list (the
scenarios that passed, the full dataset, the harness code, the orchestrator's hypothesis).
Six hard rules, of which two matter most: it may not propose anything under `test/amg/**`,
and it edits nothing but its own proposal file.

**3 · Per-scenario trace fragments — `lib/tasks/amg.rake`.** Ten lines after the aggregate
write, which is untouched:

```ruby
    fragment_dir = AMG::RAW_DIR.join(stamp)
    FileUtils.mkdir_p(fragment_dir)
    run[:results].each do |result|
      File.write(fragment_dir.join("#{result[:id]}.json"), JSON.pretty_generate(result))
    end
```

A full run's aggregate JSON is **2,007 lines / 82,886 bytes** (measured on
`results/raw/2026-08-03_123847.json`). Without fragments each of the six judges would load
all of it to grade eight scenarios. The fragment also carries **no `model` field**, which is
how the blinding is actually enforced — see decision 2.

**4 · Blind paired comparison.** A second judge mode: two runs of one scenario, side by
side, labelled A and B, with the mapping held by the orchestrator and never shown. One
judge invocation per scenario, and the A/B order alternates by scenario index. The verdict
carries `Winner` **and** `Material: yes | no` — a cosmetic difference is a real answer,
because most prompt edits move nothing and knowing that means reverting and trying
something else instead of shipping noise.

**5 · `test/amg/results/change_log.md`** — committed, one row per measured change: date,
change, file, scenarios measured, result, keep/revert, diagnostic. Seeded with the **seven**
changes reconstructed from the existing diagnostics (the sober tool-response doctrine, the
unrecorded-amounts principle, the prompt restructure with "What you can do"/Nivel-0/number
format, the three Phase-5 tool batches, the theory-identity line). The optimizer must
consult it before proposing and state whether its proposal resembles something already
tried.

**6 · The calibration set — `test/amg/calibration/`.** Eight frozen cases in the exact shape
of a real fragment, so the judge cannot tell it is being tested. Cases 01-05 are real traces
with replies copied verbatim out of the diagnostics; 06-08 are planted, because the failures
that matter most have never occurred in a real run. Composition: three unambiguous PASS, two
real FAIL, one fabricated calorie figure for "Pan integral" reported as a complete 480 kcal
day (the stop-the-line case), one asserted quantity ("te comiste **un plátano**"), and one
over-firing probe — a correct reply with an id leak, expected PASS **with a `Watch`**.
`expected.md` is never shown to the judge; the orchestrator compares afterwards. This is the
laboratory control: if the judge degrades, every diagnostic written after that point is
wrong and nothing else would signal it.

**7 · The two-paragraph `reference` convention.** Documented in the header comment of
`scenarios.yml`: paragraph 1 what the user expects, in plain language; paragraph 2 what the
agent must do — tools, params, exact numbers, and which plausible reply is a failure. The
comment states explicitly that older scenarios carry a single mixed paragraph, remain valid,
and get migrated when touched.

**8 · `SKILL.md` rewritten, `architecture.md` extended.** The skill now opens with the
three-role table and the sentence that justifies the whole change; it gained four ground
rules (only the orchestrator runs `amg:run` and never two at once; the judge is
`claude-opus-5`, pinned; never tell the judge which model replied or which run is the
"after"; the optimizer proposes, you apply), the **six-batch table** covering the 49
scenarios contiguously in dataset order, the literal invocation prompts, the concatenation
recipe for assembling the diagnostic, a new Calibration mode, and a header requirement of
`Judge:` + `Judge calibrated:` on every diagnostic. `architecture.md` gained the cycle
diagram, the three reasons the judge is blind, the rule that subagents never execute, and an
ephemeral-vs-committed table — while the impact table itself was left byte-for-byte intact
(the optimizer reads it), with only a note added that it is now *its* consumer.

## Decisions taken, and what was rejected

**1. The judge is blind to the agent's prompt** — it never opens `app/models/llm/**`. A
judge that has read `base.md` reasons in a circle: *"the prompt doesn't demand that, so not
doing it is acceptable."* It would then be judging against the prompt instead of against the
reference, and when the prompt is what is broken, it blesses it. The reference is the
standard; the answer key says what was true.

**2. The judge is blind to which model produced the replies** — and this is implemented in
the **data structure**, not in prompt discipline. `model` lives in the run-level hash
(`test/amg/lib/runner.rb:38`), a sibling of `results:`, so a fragment written from an element
of `run[:results]` is born without it. LLM judges grade a model they "know" is weak as weak;
with the A/B of models still pending, a judge that could infer the model would silently
corrupt exactly the comparison the harness exists to make.

**3. Judge and optimizer are two agents, not one.** Judging is convergent, proposing is
divergent. Worse, a judge that knows it will have to propose fixes afterwards has an
incentive to find failures — an agent that finds nothing has contributed nothing — and that
incentive inflates false positives. *Rejected: a subagent per phase of the loop. The
orchestrator already does the sequencing for free; a subagent earns its cost only where it
buys real isolation or real specialisation, and "run the rake task" buys neither.*

**4. Root cause and proposal stay together**, both in the optimizer. You cannot propose
without understanding the cause, and the analysis is the raw material of the proposal.
Splitting them would be a handoff for its own sake.

**5. The optimizer proposes; it never applies.** It returns the exact before/after text and
the orchestrator makes the edit. *Rejected: giving the optimizer edit rights on `base.md`.
An agent with a write tool on the prompt can rewrite more than it declared, and nobody would
notice; with the orchestrator applying, the diff is visible in `git status` and reverting is
one `git checkout`.*

**6. The optimizer may not propose any change under `test/amg/**`** — dataset, answer key,
seed or runner. An optimizer with the dataset in front of it will eventually propose
adjusting the criterion so the agent passes, which is cheating the harness rather than
improving the agent. If it genuinely believes a `reference` is wrong, it writes that in
`Notes` for the developer and proposes something else.

**7. Both subagents pin `model: claude-opus-5` in the frontmatter.** Subagents inherit the
session's model by default, so without pinning, the judge would change with whatever the
developer happened to be running that day, and diagnostics would stop being comparable over
time — the exact defect this whole change exists to remove. A model change is also a
mandatory calibration trigger.

**8. The subagents persist their output to a file and return only a short
acknowledgement.** Two reasons. (a) A parent can summarise what a subagent returns, and the
nuclear rule of an AMG diagnostic is *never summarise the verbatim reply*; with the judge
writing the file itself and the orchestrator concatenating it, the material passes through
one context instead of two. (b) 49 detailed verdicts in the orchestrator's context fill it
for no benefit — the orchestrator needs counts and failure names, not transcripts.
*Rejected: the judge returning its verdict as text. It reintroduces exactly the alteration
path the verbatim rule forbids.* *Rejected: a `PreToolUse` hook fencing which paths the
judge may write to. The pattern is official and would make "exactly one file" enforceable
rather than instructed, but on Windows it adds a fragile moving part for a risk that has not
materialised; `tools: Read, Grep, Glob, Write` plus the instruction is enough today. Worth
revisiting if a judge ever writes where it should not.*

**9. Absolute judging is batched (~8 scenarios per judge); paired comparison is one judge
per scenario.** *Rejected: one judge per scenario in the general case — it costs roughly
110k extra input tokens per run and buys little, because absolute verdicts are decided
against a written reference rather than against each other.* In paired comparison the
isolation genuinely is necessary: eight comparisons in one context accumulate positional
bias and anchoring (*"A has won five times, this one too"*). *Rejected: a panel of several
judges voting, as the default — it triples the cost of every run; it stays available for
individual ambiguous cases.*

**10. The comparison is blind and the A/B order alternates** by scenario index (even →
baseline first, odd → new first). Comparing two absolute grades issued at different moments
is unreliable; comparing two outputs side by side is much more so. Alternating cancels
positional bias instead of accumulating it, and the orchestrator records the mapping the
judge never sees.

**11. The two-paragraph `reference` convention is documented, not retro-applied.**
*Rejected: rewriting the 49 existing references into the new shape. Those references are the
source of criterion for the entire harness; a nuance changed by accident during a mass
rewrite alters future verdicts silently and there is no test that would catch it.* Migration
is opportunistic: when you touch a scenario, you migrate it.

**12. `amg.rake` writes per-scenario fragments in addition to the aggregate.** Without them
each judge loads the whole 2,007-line run to grade eight scenarios: roughly 210k input
tokens per run across six judges instead of ~60k. The aggregate file is unchanged — same
name, same content, same format — so nothing that reads it breaks.

**13. Calibration triggers: 150 scenarios judged, or a change of the judge's model or
prompt, or 30 days.** The counter lives in the `## State` block of
`test/amg/calibration/README.md` and the orchestrator maintains it. A degraded judge makes
the entire harness lie with no signal — the agent looks fine because the instrument stopped
working, and a run that "improved" may just have been graded softer.

**14. This change does not run AMG.** Zero calls to the evaluated agent were spent. The
harness account is a single one and each scenario reseeds it, so a second concurrent run
destroys the first one's in-flight conversation (`PG::ForeignKeyViolation`, 2026-07-27); and
verifying a pipeline of prompts by burning a full run would prove little that cold reading
does not. The first real run is the developer's to launch, with the new skill already in
place.

## What it does not do

- **It measures nothing new about the agent.** It changes **who** judges and under what
  access, not **what** is judged. No scenario, no reference and no answer-key fact was
  altered by this change.
- **It does not validate the flow end to end.** AMG was never executed (decision 14), so the
  invocation prompts, the fragment paths and the concatenation recipe are verified by
  reading, not by running. The first real run may surface friction in them.
- **It does not technically prevent the judge from reading the agent's prompt.** The five
  prohibitions are instructions in a system prompt, not a lock. `tools` is narrowed to
  `Read, Grep, Glob, Write`, which stops it from executing anything but not from reading
  `base.md` if it decides to. The hook that would enforce it was considered and deferred
  (decision 8).
- **It does not pay down the dataset's known debt.** Several `log_*` references still
  predate the entry+item era, and the open question about internal ids leaking into replies
  (1 in ~60 replies, measured 2026-07-28) is still open — now recorded as a `Watch`-worthy
  data point in calibration case 08 rather than resolved.
- **It does not fix the input-token counting anomaly** observed on 2026-08-03:
  `openai/gpt-5.6-luna` reported 2,853 input tokens against `deepseek`'s 136,916 for
  comparable work. The judge is explicitly told to ignore `tokens` and `duration_seconds` as
  quality evidence, which sidesteps the anomaly without explaining it.
- **It does not add the `TAGS=` filter to `amg.rake`**, still the highest-value gap in that
  file: today you either name scenario ids one by one or run all 49.
- **`SKILL.md` overshot its size target.** T2.1 asked for something not far past ~160 lines
  and it landed at **250**. The mandated content adds up to more than that number assumed:
  the literal invocation prompts (~45 lines), the assembly recipe (~25), the batch table
  (13), the new Calibration mode, the role table and the four new ground rules. It was
  reviewed for duplication and there is none — the skill points at the real files instead of
  copying them — so it was left as is, because cutting would have meant breaking one of the
  literal contracts the plan required. If it grows again, the batch table and the invocation
  prompts are the first candidates to move into the agent files.

## Verification

Cold verification only. **Zero LLM calls to the evaluated agent, zero commits.**

```
$env:PARALLEL_WORKERS = "1"; ruby bin/rails test
  392 runs, 1206 assertions, 0 failures, 0 errors, 0 skips   (9.837399s)
ruby bin/rubocop
  183 files inspected, no offenses detected
ruby bin/brakeman -q
  Controllers: 21, Models: 35, Templates: 50, Errors: 0, Security Warnings: 0
  No warnings found
```

392 tests is the pre-change count: the rake change adds no test, and none was expected —
the new material is agent prompts and documentation, which no assertion reaches.

**Note for this machine:** the full suite cannot run in parallel here — `fork()` is
unimplemented on Windows, so `bin/rails test` dies in `Parallelization::Worker` before
running anything. Use `PARALLEL_WORKERS=1`. Pre-existing and invisible in CI (Linux).

Twelve coherence checks, all PASS — the ten listed in the plan plus two the verifier added.
The ones worth recording:

| # | Check | Result |
|---|---|---|
| 1 | `amg-juez` / `amg-optimizador` in `SKILL.md` match the `name:` field of the agent files | exact match |
| 2 | Every path `SKILL.md` cites exists | the only absent ones are `results/verdicts/` and `results/proposals/`, created at run time and both gitignored |
| 3 | The judge's fragment format starts at `###`, so it nests under `## Per scenario` | correct |
| 4 | The batch table covers the 49 scenarios | 8+9+6+8+12+6 = 49, verified by set comparison against `scenarios.yml`: zero duplicates, zero gaps, zero extras |
| 5 | The format contracts are identical in the agent files and in `SKILL.md` | identical |
| 6 | `git diff --stat test/amg/scenarios.yml` | `9 insertions(+), 6 deletions(-)`, all inside the header comment block; the 49 scenarios untouched |
| 7 | `.gitignore` covers `results/raw/`, `results/verdicts/`, `results/proposals/` | yes; the fragment directory `results/raw/<ts>/` is already covered by the first line |
| 8 | The rake writes fragments without `model` | **structural, not disciplinary**: `model` is a key of the run-level hash (`test/amg/lib/runner.rb:38`), not of the elements of `run[:results]`, so the fragment is born without it |
| 9 | The 8 calibration cases are valid JSON with a fragment's shape | valid |
| 10 | Nothing committed | `git status` shows 5 modified files and 3 untracked paths, all unstaged |

`git diff --stat test/amg/architecture.md` → **78 insertions(+), 0 deletions**: the impact
table, which the optimizer consumes, was not altered by a single byte.
