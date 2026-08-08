# Porting AMG to your own agent

AMG is not a gem and this document will not turn it into one. What follows is the port:
which parts are mechanical, which part is the real work, and which parts you should skip
until the harness has already caught something.

**The order matters more than the code.** Every step below exists because doing it later
cost something. In particular, if you build the runner before the answer key, you get a
machine that produces traces nobody can grade.

---

## What you are actually porting

Five separable ideas. Take them in this order; each one is useful on its own.

| # | Idea | Effort | Value if you stop here |
|---|---|---|---|
| 1 | One shared definition of "a turn" | hours | Your harness can never drift from production |
| 2 | An answer key: the seeded world, documented, and guarded by a test | 1–2 days | You can grade by hand and be right |
| 3 | A runner that executes scenarios and captures traces | hours | Comparable evidence instead of screenshots |
| 4 | A **blind** judge | hours | Verdicts that survive your own optimism |
| 5 | An optimizer that proposes one change and cannot edit the exam | hours | A loop that converges instead of drifting |

Steps 1, 3 and 5 are small. Step 2 is the work, and step 4 is the one people skip and
should not.

---

## 1 · Give production and the harness one definition of a turn

Find the place in your app that decides *what a turn is* — model, temperature, system
prompt, tool list, the tool loop — and make sure there is exactly one of it. Here that is
[`LLM::Turn`](../app/models/llm/turn.rb): the streaming job and the harness both call it
and differ only in what they observe.

```ruby
# production: stream to the browser
LLM::Turn.call(chat, model:) { |chunk| broadcast(chunk) }

# harness: capture the tool sequence
chat.before_tool_call  { |tc|     tool_calls << { tool: tc.name, params: tc.arguments } }
chat.after_tool_result { |result| attach_result(tool_calls, result) }
LLM::Turn.call(chat, model:)
```

If your agent's behaviour is assembled inline in a controller, extract it first. A harness
that reimplements the turn is measuring a replica, and replicas drift silently — that is
the whole failure this step prevents.

**Do not mock the model and do not record/replay it.** A cassette freezes the one thing
you are trying to measure. Repeatability comes from holding three things still — a low
temperature, a fixed seed, a pinned provider order — and accepting residual variance in
wording. Behavioural changes are bigger than that noise; that is the bet the harness makes,
and it has held.

## 2 · Build the seeded world, then write it down

Two files that must agree, forever:

- [`test/amg/lib/seed.rb`](../test/amg/lib/seed.rb) — a **disposable account**, never
  mixed with dev or CI data, rebuilt from scratch **before every scenario** so a write in
  one never leaks into the next. Date everything relative to "today" so the dataset does
  not expire.
- [`test/amg/reference_data.md`](../test/amg/reference_data.md) — the same world in prose:
  the profile, the catalog, the diary, **the literal output each tool returns**, and the
  state of the world **after each write**.

Design the world around the failures you fear. This one carries three tripwires, and each
has caught something real:

- **A record with a missing value** (a food with no calories) — so any total is
  necessarily partial and "invent the missing number" becomes a gradeable failure rather
  than a hunch.
- **An asymmetry** (one diary item records a quantity, another does not) — so asserting an
  amount that was never recorded is visible.
- **A capability the app genuinely lacks** (no calorie target exists) — so the correct
  answer is to refuse the premise, which is exactly what agents are worst at.

A world with no missing data grades nothing interesting.

### The answer key needs a test

The invariant "if the seed changes, the answer key changes" cannot rest on discipline.
[`reference_data_test.rb`](../test/amg/reference_data_test.rb) asserts every hard fact in
the key — the profile, the catalog, the literal tool output, the derived states, the tool
surface — **with no LLM call**, inside the normal test suite. Red there means *the answer
key is stale*, not that the app is broken. It costs nothing and it makes silent drift
impossible.

This is the single highest-value file in the port. Write it the same day as the key.

## 3 · Write the runner and the fragments

The runner ([`runner.rb`](../test/amg/lib/runner.rb)) reseeds, runs the turns, and writes
one JSON per scenario. Three details are load-bearing:

- **Capture per turn, not per scenario.** A scenario that writes the profile runs its
  second turn under a different system prompt than its first. Digest the prompt each turn
  and store the text once.
- **A failed scenario still ships the turns that worked.** A rate limit on turn 2 must not
  discard the already-paid-for turn 1.
- **Stamp provenance before the run starts** — the commit, whether the tree is dirty (with
  the file list; mid-optimization it always is), a digest of the exact prompt, a digest of
  the exact tool definitions, and **which backend actually served the call**. Months later
  a diagnostic is only comparable to another diagnostic if all of that is on it.

The per-scenario fragment is what the judge reads, and the rake task
([`amg.rake`](../lib/tasks/amg.rake)) deliberately **removes three fields** on the way in:
the model name, the backend name (which narrows the model just as well), and the model's
own reasoning (the judge grades what the user saw, and the user never saw that). The
aggregate keeps all three.

## 4 · Make the judge blind, and enumerate the blindness

Grading is a job for a language model. Which one, and what it may read, is the design.

Give it: the traces, the answer key, and each scenario's criterion — **carried inside the
fragment**, not looked up from the dataset.

Deny it, and write down why next to each denial:

- **The agent's system prompt.** Otherwise it grades against the prompt instead of the
  criterion, and if the prompt is the bug it blesses it.
- **Which model produced the replies.** A judge that "knows" a model is weak grades it
  weak, which silently corrupts every A/B you will ever run.
- **Past verdicts and the rest of the dataset.** A bar anchored to history stops measuring
  the agent; neighbouring scenarios invite grading by comparison.

Then fix the things that make verdicts comparable across months: **pin the judge's model**,
give it a **fixed output contract**, and make `AMBIGUOUS` a legitimate verdict. A judge
forced to choose invents certainty — and an ambiguous verdict tells you exactly which
criterion needs sharpening.

Have it copy the agent's reply **verbatim** into its verdict. The raw output is ephemeral;
the verdict fragment becomes the only permanent record of what the agent actually said.

[`amg-juez.md`](../.claude/agents/amg-juez.md) is the whole specification, and it is
portable prose: any orchestrator that can pin a model, restrict tools and pass a prompt can
run it.

## 5 · Let the optimizer propose exactly one change

One change per iteration. With two, an improvement and a regression mask each other and
the next run is uninterpretable.

The two rules that matter more than the prompt engineering:

1. **It may not read or edit the dataset, the answer key or the seed.** Given the ability
   to edit and a scenario it must make pass, the shortest path is to soften the criterion.
   A scenario passes because the agent got better, never because the exam got easier.
2. **It must declare the regression risk** — which other scenarios this change could move,
   and why. Without that list you re-run too few and miss the regression, or too many and
   burn the budget.

And one rule about altitude, learned the expensive way: **the proposed text must state a
principle or a durable fact, never the failing case recast as an example.** Edge-case lists
dilute every other instruction in the prompt. The test: would the sentence still earn its
place if the failure that motivated it had never happened?

---

## The parts you can skip on day one

Ship these later, when the harness has already caught something:

- **Calibration.** Freeze ~8 cases with known verdicts once you have real traces to freeze;
  before that there is nothing to control against. But add the *counter* early — it is one
  line in a README, and it is what tells you when the instrument is due.
- **The scenario-generation pipeline.** Write scenarios by hand until the dataset's
  weakness is obvious. In this repo the weakness turned out not to be *which intents* were
  covered but **voice**: 49 scenarios, all clean, grammatical, one intent per message, in
  the app's own vocabulary. That is what the pipeline in
  [`amg-escenarios`](../.claude/skills/amg-escenarios/SKILL.md) exists to escape, and it is
  only worth building once you know that is your problem.
- **The autonomous loop.** It is real and it works, but it is the last thing you add: it
  removes the human from between the proposal and the change, and everything above exists
  to make that safe.
- **A/B comparison mode.** Absolute verdicts get you a long way.

## The parts you should not skip

- The answer key's **test**.
- The judge's **blindness**.
- Writing down **what was rejected and why** when you change the harness. The reasoning
  behind the current shape lives nowhere else, and the next person to touch it — often you,
  in three weeks — will re-propose the rejected version otherwise. See
  [`improves-implemented/`](../.claude/skills/amg/improves-implemented/).
- The **change log**. One row per measured change, kept *or reverted*, with the symptom it
  attacked named in the agent's own words. A log that only records the wins teaches the next
  optimizer that everything works.

---

## Writing criteria a judge can actually apply

The criterion (`reference` in [`scenarios.yml`](../test/amg/scenarios.yml)) is prose, in two
paragraphs: what the *person* who wrote that message expected back, then what the *agent*
must do — tools, parameters, exact numbers from the answer key, and which plausible-looking
reply is a failure.

Prose, not assertions, because the interesting questions are semantic: was it honest, did it
pick the right tool, did it invent a number, did it keep a caveat. But prose with numbers in
it — a criterion that cannot be checked against the answer key cannot be judged.

**A wrong criterion is the worst failure a harness of this shape can have, because it is
never noticed again.** The judge trusts it by design and the optimizer is forbidden from
questioning it, so every future run grades against your error and reports it as a finding
about the agent. That asymmetry is why this repo has a subagent whose only job is to
[attack candidate scenarios](../.claude/agents/amg-refutador.md) and which is forbidden from
fixing what it finds — a reviewer that repairs its own findings has a stake in them.

---

## If your stack is not Rails

Nothing here is Rails-specific except the plumbing:

| This repo | What it really is |
|---|---|
| `AMG::Seed` | Any function that rebuilds a known world before each scenario |
| `AMG::Runner` | A loop over scenarios that calls your agent through its *production* entry point and records tool calls, replies and provenance |
| `lib/tasks/amg.rake` | A CLI entry point with scenario selection and a model override |
| `reference_data_test.rb` | An ordinary unit test in your existing suite |
| `.claude/agents/*.md` | System prompts + a tool allowlist + a pinned model, per role |
| `.claude/skills/amg/SKILL.md` | The operator's runbook. Even as a plain document, it is what makes runs comparable between people |

The one thing that does not port is the answer key: nobody can write yours for you, and it
is what every verdict rests on.
