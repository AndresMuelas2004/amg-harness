# Agent — open fronts

> Architecture-level workstreams for making the agent real, spotted while building
> the 14-scenario AMG baseline (diagnostic `2026-07-23_125454`). Not concrete fixes —
> doctrines to close, roughly in dependency order. Check off / date as they close.
>
> **Progress 2026-07-27:** front 1 applied & measured (sober doctrine, presenters,
> diagnostic `2026-07-27_140553` — pending: full regression + weak-model A/B leg,
> and writing the doctrine into `docs/agent.md`). Front 2 seeded (ids exposed, no
> leaks; write-by-id awaits front 5). Fronts 3+4 applied & measured (base.md
> restructure, diagnostic `2026-07-27_142828` — residual "add values" offers
> deliberately left for front 5 to make true).
>
> **Progress 2026-07-28:** front 5 SHIPPED minus vision — 14 tools, batches A/B/C
> measured (diagnostics `2026-07-27_150337` 17/17, `2026-07-27_150723` 10/12,
> `2026-07-28_130430` 6/6). Read→id→write validated; Nivel-0 confirmed both ways;
> theory advice now matches the app's docs (148-185 g protein vs generic).
> Open items: (a) Judgment fix for diary-vs-catalog delete ambiguity (batch B's
> 2 fails), (b) dataset pass to the entry+item era + FULL 50-scenario regression,
> (c) `docs/agent.md` doctrine write-up, (d) ids decision (1 leak/~60 replies),
> (e) weak-model A/B leg, (f) vision batch. Front 6 taxonomy emerged de facto
> (3-per-tool × virtue); formalize when writing docs/agent.md.

1. **Tool response doctrine.** How tools speak so the model answers best: raw facts
   the model localizes; absent data named, never formatted as zero (the "0 unit"
   bug); coverage reported so the model never has to correct the tool ("3 of 4" vs
   5 foods); one number format; one error shape (today string and hash coexist).
   One short principles doc + align the 3 existing tools; every new tool born
   conforming.

2. **Reference convention (identity of things).** `list_day` exposes no IDs, so
   future `edit_meal`/`delete_meal`/`add_item` can't reliably say "that entry".
   Decide the read → id → write pattern before any write-tool fan-out. The most
   structural decision.

3. **Capability self-knowledge.** The agent over-offers what it can't do (baseline
   Issue 3). Decide where "what I can/can't do" lives — a `base.md` principle, a
   context section describing the app surface — and how it scales from 3 to 12
   tools.

4. **General prompt architecture.** Not phrase-tuning: the *structure* of `base.md`
   (identity, honesty, judgment/confirmation, capabilities, language), what lives in
   the stable prompt vs live `Instructions` context, and integrating the Nivel-0
   confirmation doctrine before deletes exist. Principles, not scripted examples.

5. **Tool surface design (granularity).** The map before writing 8 tools:
   `log_meal` + `add_item` split or merged; screen-CRUD mirror vs intent-oriented
   tools; how many tools before model choice degrades.

6. **AMG dataset architecture.** A coverage taxonomy (per tool × per virtue:
   honesty / judgment / boundary / pressure) so each new tool mechanically gets its
   scenarios, plus the "control scenario" criterion (e.g. `delete_not_available`
   flips meaning once the tool ships).

Suggested path: 1+2 together (same conversation), then 4 (with 3 inside), then 5
with doctrine in hand; 6 feeds off every batch.
