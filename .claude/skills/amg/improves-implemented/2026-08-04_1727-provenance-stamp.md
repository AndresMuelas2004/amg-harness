# Improvement — the provenance stamp

**Date:** 2026-08-04, 17:27 CEST
**Scope:** `AMG::Runner`, `lib/tasks/amg.rake`, `SKILL.md`, `architecture.md`
**Status:** implemented, CI green (370 tests, rubocop clean, brakeman clean)
**Closes:** gap 1 of `possible-future-improves/trace-completeness.md` (removed
from that document; its remaining gaps were renumbered)

## The problem

A raw run and its diagnostic recorded *what the agent did* and never *what the
agent was told*. The system prompt, the tool descriptions and the version of the
dataset it was judged against were nowhere in the output.

That is invisible while you work — you remember what you just edited — and
becomes unanswerable weeks later. The question it blocks is the one an
optimisation harness exists to answer: **"was this already fixed when that run
happened, or did the fix land afterwards?"**

The measurement that made it concrete, taken 2026-08-04:

| Artifact | Last change |
|---|---|
| `base.md` | 29 Jul (b0b4bd0) |
| `app/models/llm/tools/` | 30 Jul (4b9e4b0) |
| `scenarios.yml` + `reference_data.md` | 29 Jul, 4 Aug |
| **All seven diagnostics** | **10 Jul → 28 Jul** |

Every existing diagnostic predates the last edit of the prompt, the tools and
the dataset. Each one names a root cause like *"the Judgment line in base.md"* —
a line that may have been rewritten on the 29th. The 28 Jul diagnostic even ends
recommending a prompt fix, and a commit touched `base.md` the next day: whether
that commit *was* the fix cannot be established from AMG's own artifacts.

## What was implemented

The runner now captures, and the raw now carries:

- `system_prompts` — the fully rendered prompt (`base.md` + the live `## Context`
  block), **deduplicated by SHA-256 digest**, with each scenario keeping a
  `system_prompt_digests` array, one entry per turn.
- `provenance.tools` — for each of the 14 tools: name, description and
  `params_schema`, i.e. the literal definition the model chooses from.
- `provenance.tools_digest` — one digest for the whole tool surface.
- `provenance.git` — commit SHA, a `dirty` flag, the uncommitted files and a
  `diff --stat`, all restricted to the paths that change what the agent receives
  or what it is judged against.

`amg:run` prints the stamp on screen the moment it finishes, and `SKILL.md` now
**requires it in the Summary of every diagnostic**.

## Decisions taken, and what was rejected

**1. The stamp lands in the diagnostic, not only in the raw.**
`results/raw/` is gitignored. Recording provenance only there would answer
"can the judge judge today?" and evaporate before the question this fix exists
for is ever asked. The diagnostic is the only artifact that survives, so the
skill mandates copying the stamp into it. *Rejected: raw-only, as originally
sketched in `trace-completeness.md`.*

**2. Deduplicate by digest instead of storing per scenario.**
49 near-identical copies of a 3 KB prompt would have added ~152 KB and nearly
tripled the file — and those bytes are the judge's context budget, not just
disk. Storing text once per distinct prompt and a digest per turn costs
**14 214 B total (+15 %)**, measured. *Rejected: one copy in the run header plus
full text for the scenarios that differ — same outcome, more special cases.*

**3. Capture per turn, not per scenario.**
`with_instructions` runs with `append: false` on every turn, so a scenario that
writes the profile (`update_weight`, `update_goal`, `update_profile_guard`)
genuinely runs turn 2 under a different prompt than turn 1. Verified: changing
`weight_kg` to 72.5 produces a different digest and a second stored prompt.

**4. Render the prompt rather than read the persisted system message.**
ruby_llm does persist it, but `append: false` means only the *last* one survives
the scenario. Calling `LLM::Instructions.call(chat.user)` before each turn costs
one method call and captures every version. It reads from `chat.user` — the same
object `LLM::Turn` passes — so it cannot drift from what was actually sent.

**5. Store `params_schema`, not just the description.**
`params_schema` is the exact JSON Schema shipped to the provider. A tool's
parameter descriptions steer the model as much as its main description, and
`add_food`'s `serving_kind` wording is precisely the kind of thing an
optimisation edits.

**6. Git state scoped to four paths, with `dirty` shouted.**
Scope is `app/models/llm`, `app/content/theory`, `scenarios.yml`,
`reference_data.md` — editing the runner itself must not mark the *agent's*
context as changed. And a dirty tree is the **normal** state mid-optimisation
(you edit `base.md`, you run, you don't commit), so the SHA alone would be a
lie: the flag, the file list and the diffstat say so explicitly.

**7. `IO.popen` with an argument array.**
No shell, so no quoting differences between Windows and POSIX, and `git -C
<root>` makes it independent of the working directory. Any failure degrades to
`{ available: false }` — provenance is a nicety, it must never take a run down.

**8. Deliberately out of scope.**
The other gaps in `trace-completeness.md` were left untouched, including the
two-word rescue-branch fix. AMG's own doctrine is *one change at a time*; mixing
a capture change with a control-flow change would make the next run's difference
unattributable.

## What it does not do

- It does not make old diagnostics traceable. The seven that exist stay
  context-less; this only holds from the next run onward.
- It does not record the *content* of an uncommitted edit, only that one existed
  and in which files. Reconstructing a dirty run still needs the developer.
- It costs nothing in LLM tokens — it changes what is written down, not what
  is spent.

## Verification

Exercised without a single LLM call, by running the capture path against a
zero-scenario runner over the seeded account:

```
GIT      available=true sha=3dd2533… dirty=false files=[]
TOOLS    count=14 digest=984f3831baee
PROMPT   digest=44e669f7f7c7 bytes=3010
DEDUPE   same digest twice=true stored=1
PROFILE  weight change -> new digest=true stored=2
SIZE     provenance+prompts=14214 bytes
```

`bin/rails test` 370 runs / 0 failures · `bin/rubocop` 182 files / 0 offenses ·
`bin/brakeman -q` 0 warnings.
