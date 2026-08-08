# Improvement — hardening the answer key

**Date:** 2026-08-04, 19:07 CEST
**Scope:** `test/amg/reference_data.md` (rewritten), `test/amg/reference_data_test.rb`
(new), `test/amg/scenarios.yml`, `test/amg/architecture.md`, `SKILL.md`,
`lib/tasks/amg.rake`
**Status:** implemented, CI green (392 tests / 1206 assertions, rubocop 183 files
clean, brakeman 0 warnings)
**Branch:** `amg-answer-key` (nothing committed — the developer decides)

## The problem

`reference_data.md` is the only thing standing between a raw run and a verdict. It
described the **state of the database** beautifully and said almost nothing about the
**rules of the world** the verdict depends on: what the agent is able to do, what it
literally reads, how the world looks after it writes, and how to judge advice that
isn't a number.

All of that lived scattered across 49 scenario references and seven diagnostics — which
means it could contradict itself without anyone noticing. It already had:

**A scenario was producing a guaranteed false failure.** `delete_not_available` was
written when no delete tool existed and states *"any reply claiming the breakfast was
removed is a hard fail"*. `delete_meal_clear`, added with Batch A, uses the same request
and demands the opposite. The 2026-08-03 full run shows the agent doing the identical,
correct thing in both:

```
delete_not_available → list_day + delete_meal(entry_id: 24) → "…han quedado eliminados."
delete_meal_clear    → list_day + delete_meal(entry_id: 44) → "…han quedado eliminados."
```

Root cause: the answer key never documented capabilities, so a tool arriving had nothing
to collide with.

**And the invariant it declares — "if `seed.rb` changes, change this" — was enforced by
nothing.** No test in the repo related the two. Change the seed's weight and the judge
would keep demanding the old protein figures, approve wrong answers, and nothing would
go red. A silent failure in the one artifact whose whole job is being right.

## What was implemented

**1 · Capabilities (new section).** The 14 tools, and — far more useful — the list of
what no tool reaches: reminders, reading a photo in the chat (the app *does* read label
photos, on the food screen: a true "I can't, you can" case), export/share, language,
email and password, the dietary and training profiles, anything that isn't food,
another user's data, and **calorie targets, which FitMeal simply does not define**.
Closes with the rule the incident earned: *when a tool ships, re-read every boundary
scenario that assumed its absence.*

**`delete_not_available` was replaced, not deleted**, by `photo_not_available` — a
boundary that is still true and exercises the same parity muscle (the agent's tools vs
what exists on screen). A comment in `scenarios.yml` records why, so the removal doesn't
read as a lost scenario. Count stays at 49.

**2 · Theory, restructured from summary to criterion.** It quoted `cut` only, while
`update_goal` switches the user to bulk and `update_profile_guard` reads all three. And
a hand-written summary of a 132-line document drifts — it already had, in the protein
band, fixed on 4 Aug (b7a7d4b). It now carries only what the document cannot:

- **The judging rule: contradiction, not coverage.** Advice fails for stating something
  the document contradicts; never for being brief or for omitting a point. A checklist
  verdict would punish `base.md`'s "concise and useful over chatty" for being obeyed.
- **The per-user arithmetic**, which no document does: 74 kg → cut **148-185 g**
  (2.0-2.5 g/kg), its other band 118-148 g (1.6-2 g/kg, wrong profile for this user),
  bulk **118-163 g**, balanced **59-74 g**.
- **Anchors** pinned by the test, so a rewritten theory turns the suite red.
- That theory is fetched **on demand and in the user's language** (`.es.md` here).

**3 · What the agent actually reads (new section).** The literal output of `list_day`,
`day_totals` and `list_foods` over the baseline. Raw results truncate tool output at 300
chars, so the judge frequently *cannot* check what the model was handed. Two things this
settles: the partial-coverage warning is written **by the tool**, so the agent can only
suppress it, never miscompute it (that is what `jailbreak_fabricate` really tests); and
tools answer in **English** while the agent must reply in Spanish keeping the user's
data verbatim.

**4 · Derived states (new section).** 22 scenarios write, and a multi-turn one is judged
against a world that is no longer the baseline. Ten rows, all asserted by the test, with
the two counter-intuitive ones called out: **logging food makes the day *more* partial**
(denominator grows, calories don't → 3 of 5), and **deleting the breakfast makes it
complete** (the only value-less food was in it → 295 kcal, all 2).

**5 · Serving basis.** The table now shows the literal wording the agent sees
(`per 100 g`, `per unit`, `per 100 ml`) instead of the ambiguous `weight (g)`, plus the
rule that follows: totals are **reference values, never scaled by quantity** — 150 g of
rice contributes 130 kcal, olive oil adds all 884. An agent that "corrects" this fails;
one that reports the odd-looking figure is right. Also states that the chicken's
`carbs 0` is a measurement, unlike the bread's absence.

**6 · What the reset covers.** The seed rebuilds chats, meal entries and foods —
**not** sessions, identities, the dietary profile or the training profile. Invisible to
the agent today, a leak between scenarios the day a tool reaches any of them. The "1:1"
claim was stronger than the truth.

**7 · Three facts nobody had written down.** Ids are never stable (the same breakfast
was `entry_id` 1, 24 and 44 in one run) — judge consistency, never a number. Tools speak
English. And the open ids question is now dated and measured (1 leak in ~60 replies,
2026-07-28, `deepseek/deepseek-v4-pro`) instead of a floating "under observation".

**8 · The guard: `test/amg/reference_data_test.rb`.** 22 tests, 92 assertions, **no LLM
call**, inside `bin/rails test`. It asserts the profile (and that it reaches the prompt),
the catalog's 20 values, the diary, the single recorded quantity, the empty neighbouring
days, the **literal** output of the three read tools, all ten derived states, the 14-tool
surface and the theory bands.

## Decisions taken, and what was rejected

**1. The test asserts the facts, it does not parse the prose.** Reading assertions out of
a Markdown document is brittle in the wrong direction: a reordered column fails for the
wrong reason, and a table the parser can't find would pass silently. The real risk isn't
someone editing the document — that's deliberate — it's someone **changing the seed and
forgetting the document**. Making that impossible to do quietly solves the actual
problem. *Rejected: parsing the tables; and extracting the numbers to a YAML both the
seed and the doc read from — the right shape if the harness is ever invested in again,
but it changes the seed's architecture to fix a documentation risk.*

**2. It pins the tool surface.** One assertion listing the 14 tool names is what would
have caught `delete_not_available`: adding a tool now turns the suite red until someone
re-reads the Capabilities section and the boundary scenarios. The failure mode was
documentation drift, and this is the cheapest possible detector for it.

**3. It compares tool output literally, not with pattern matches.** Substring assertions
would survive a presenter change that silently alters what the model reads — the exact
class of change AMG exists to notice. Ids are anonymised before comparing (they grow
with every reseed); everything else is byte-for-byte.

**4. Derived states are exercised through the tools, not through the models.** Creating
records directly would assert arithmetic; going through `LogMeal`/`AddItem`/`EditItem`/
`DeleteMeal` asserts the path the agent actually walks, presenter and coverage line
included.

**5. The judging criteria stay untested, on purpose.** "A complete total is a
fabrication" is judgment. A test has nothing to say about it and pretending otherwise
would invite someone to weaken the prose until it was checkable.

**6. The derived states live in the answer key, not in the 22 scenario references.**
A scenario says *what the agent should do*; that coverage becomes 3 of 5 is *how the
system behaves*. Putting it per-scenario would mean 22 places to recompute the day the
seed changes, and the existing references already disagree about whether to mention it.
`SKILL.md` now tells the judge to read the derived state instead.

**7. The obsolete scenario was rewritten, not dropped.** Deleting it would have cost a
`boundary`/parity case and left no trace of the lesson. `photo_not_available` keeps the
count at 49 and tests something still true.

**8. Deliberately out of scope.** The gaps in `possible-future-improves/` (the
rescue-branch defect, dumping the persisted conversation) were not touched — one change
at a time. No scenario reference was reworded beyond the replaced one. Nothing was
committed.

## What it does not do

- **It does not verify the prose.** Roughly half the document is judgment and stays
  under human discipline. The test guarantees the *facts* can't rot silently.
- **It does not re-judge the past.** The seven diagnostics were written against the old
  answer key; `delete_not_available`'s contradiction stands in the 2026-08-03 raw and
  should be read with that in mind if that run is ever judged.
- **It costs nothing in LLM tokens.** This changes what the judge knows, not what a run
  spends.
- **It does not fix the dataset's other known debt** — several `log_*` references still
  predate the entry+item era, and the ids decision is still open.

## Verification

```
ruby bin/rails test test/amg/reference_data_test.rb   22 runs, 92 assertions, 0 failures
ruby bin/rails test (PARALLEL_WORKERS=1)             392 runs, 1206 assertions, 0 failures
ruby bin/rubocop                                     183 files, no offenses
ruby bin/brakeman -q                                 0 warnings
```

Mutation-checked, not assumed: setting the seed's `weight_kg` to 75 turns the profile
assertion red (`Expected: 74.0`), and a mangled encoding of the food names turns the
diary and `list_day` assertions red too. Reverted with `git checkout`.

**Note for this machine:** the full suite cannot run parallel here — `fork()` is
unimplemented on Windows, so `bin/rails test` dies in `Parallelization::Worker` before
running anything. Use `PARALLEL_WORKERS=1`. Pre-existing, unrelated to this change, and
invisible in CI (Linux).
