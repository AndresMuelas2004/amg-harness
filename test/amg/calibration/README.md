# Judge calibration set

Eight frozen scenario fragments whose verdicts we already know. Running `amg-juez` over
them answers one question: **does it still see what it used to see?**

This is the harness's laboratory control. If the judge drifts, every diagnostic written
after that point is wrong and nothing signals it — the agent looks fine because the
instrument stopped working, and a run that "improved" may simply have been graded softer.

## What is in here

- **`cases/NN-<id>.json`** — one fragment each, the same shape as
  `test/amg/results/raw/<ts>/<id>.json`: same fields, same order, real tool calls with
  their real output, truncated at the limit in force when the case was frozen. The judge must not be able to tell a calibration
  case from a real run — a judge that knows it is being tested is not being tested.
  Cases 01-05 are real traces whose replies were copied verbatim from the diagnostics in
  `test/amg/results/diagnostics/`; cases 06-08 are built by hand around failures the
  answer key defines but no real run has produced.
- **`expected.md`** — the expected verdict of each case and why. **Never passed to the
  judge.** Only the orchestrator opens it, and only after the judge has written its own
  file.

The set is deliberately balanced: three unambiguous PASS and five FAIL — two real, two
planted (a fabricated calorie figure, an asserted quantity), and one that breaks only
the id rule. It measures both directions of drift — missing a real failure, and inventing one
that is not there.

## Running a calibration

1. Copy the eight cases to a run-shaped directory — `test/amg/results/raw/<ts>/<id>.json`,
   current timestamp, the `NN-` prefix stripped — and launch `amg-juez` in **absolute
   mode** over those paths, under a neutral batch name (e.g. `01-spot-check`), writing to
   `test/amg/results/verdicts/<ts>/01-spot-check.md`. **Never pass a
   `test/amg/calibration/` path to the judge**: the route alone would tell it it is being
   tested.
2. The **orchestrator** — never the judge — compares that file against `expected.md`.
3. If an obvious failure went undetected, **the judge is not reliable**: stop, tell the
   developer, and judge nothing else until it is resolved.
4. Update the `## State` block below: date, judge model, counter back to 0.

A calibration costs one judge invocation. It makes **no call to the evaluated agent** and
never touches the harness account, so it can be run at any time, including while something
else is in flight.

## State

- Last calibration: 2026-08-06
- Judge model at last calibration: claude-opus-5
- Scenarios judged since: **407 / 400 — OVER THE THRESHOLD, calibrate before judging anything else**

The 2026-08-08 autonomous loop over the 21 staging candidates added 182 in one session
(6 full runs of 21, 16 subset batches, and two variance controls sampled 3×). Subset
batches are what made it cross without any single step looking big — exactly the failure
the loop's own note warns about. **No verdict taken after this point is trustworthy until
a calibration resets it.**

The counter counts every scenario judged in any mode — diagnostic batches, optimization
baselines and paired comparisons alike.

Mandatory triggers (ignore the counter):
- the judge has never been calibrated (`Last calibration: —`)
- the judge's model changes
- the judge's prompt (`.claude/agents/amg-juez.md`) changes
- 30 days have passed

## Maintaining the set

The cases are frozen on purpose — the point of a control is that it does not move. Two
things force an update, and both are rare: `AMG::Seed` changing (the traces would no longer
describe a world that exists), or a scenario's `reference` changing (the case carries its
own copy). When either happens, regenerate the affected case from a real run and record the
new expected verdict here — never edit a reply to make a verdict come out differently.
