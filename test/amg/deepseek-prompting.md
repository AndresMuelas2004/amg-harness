# What the model brings — prompting `deepseek/deepseek-v4-pro`

The agent's prompt and tool descriptions were written without consulting this model's
documentation. This file closes that gap, and only that gap: it holds the facts about
the model that change **what is worth proposing** as a prompt or tool-description
change. Everything about routing, cost, context limits and API mechanics lives in
`docs/deepseek-v4-pro.md` and is not yours to act on.

Each fact is tagged with how it is known: **[doc]** from official documentation,
**[measured]** from a probe against the real endpoint on 2026-08-06.

## The model already plans — don't spend prompt on procedure

**[doc]** Thinking mode is on by default, and when it is on the model *must* emit its
complete reasoning before any tool call or final answer — it never interleaves a
half-thought and a call.

So instructions that describe a *procedure* ("think before answering", "read first,
then reply", "consider the options") buy almost nothing: the model does that anyway,
and the words still dilute every other line in the prompt. What the model cannot
generate for itself is **facts about FitMeal** and **principles that settle judgment
calls**. Those are where a proposal earns its place. This is the same conclusion your
Hard rule 7 reaches from a different direction, and it is the stronger reason for it.

## Tool descriptions are the entire interface at selection time

**[doc]** When choosing a tool and its arguments the model sees exactly three things:
the name, the description, and the parameter JSON Schema. Not the Ruby body, not the
presenter, not a comment. A description is prompt, and a parameter `desc:` is prompt.

**[doc]** Official guidance for the platform is explicit that descriptions should state
what the tool does, what it accepts and what the result covers — which is already how
these tools are written. Reaching for a longer description is rarely the fix; reaching
for a *more precise* one often is.

## Retained reasoning makes prose cost more than it looks

**[doc]** With tools present, the model's reasoning is **not** dropped from earlier
turns — every previous turn keeps its full thinking block in context. In a 14-tool
agent the context grows faster than the visible transcript suggests.

This is a reason to prefer one sharp sentence over three explanatory ones, not a reason
to fear adding a needed principle. Budget, don't starve.

## The stable half of the prompt must stay first

**[doc]** Cached prompt prefixes are billed at roughly 1/120th of a fresh read. The
system prompt is `base.md` (stable) followed by the live `## Context` block (changes
daily). That order is what makes the cache hit.

Never propose moving volatile facts — the date, the user's weight, their goal — up into
`base.md`, and never propose appending stable principles after the context block. A
change that inverts this order raises cost on every turn of every conversation.

## Not every format wobble is a prompt defect

**[measured]** The same prompt, at the same temperature, produced structurally different
replies depending on which backend OpenRouter routed to: totals came back as a markdown
table 3 times out of 3 on one provider and as prose 3 out of 3 on another.

So when a failure is about *shape* — a table appearing or vanishing, a list becoming a
paragraph, an emoji showing up — check the run's `served by` stamp before diagnosing the
prompt. If the baseline and the failing run were served by different backends, the
finding may not be about `base.md` at all. Say so in `Notes` and propose something you
can actually attribute.

## Out of bounds, as always

**[doc]** The model exposes a `reasoning_effort` control, and FitMeal never sets it —
the backend's default applies. That is a real lever, and it is **not yours**: like the
model id, the temperature and `LLM::Turn::PROVIDER_ORDER`, it belongs in `Notes` for the
developer, never in the proposal.

**[doc]** One thing to never propose at all: DeepSeek's strict function-calling mode. It
requires every property to be `required` and `additionalProperties: false`. FitMeal's
tools are deliberately built on optional parameters — recording only what the user
actually said — so strict mode is incompatible with the design, not merely unused.
