# DeepSeek V4-Pro — what is true, and for whom

> The verified reference for the model behind FitMeal's chat agent. Read it before
> changing how the agent reaches the model: routing, sampling, reasoning, context
> limits or structured output. For what the model means when *writing the prompt or a
> tool description*, read `test/amg/deepseek-prompting.md` instead — that is the slice
> the AMG optimizer is allowed to act on.

## The rule this document exists for

DeepSeek's official documentation is accurate and mostly **does not describe FitMeal**.
It documents the server-side behaviour of `api.deepseek.com`, an endpoint this app never
calls. Read carelessly, it raises alarms that dissolve one layer down — and hides the
things that actually bite.

So every claim here is placed in one of three layers, and **a Layer 1 statement means
nothing for us until it has been checked at Layer 3**:

| Layer | What it describes | Applies to FitMeal? |
|---|---|---|
| **1 — Native API** | `api.deepseek.com` server policy | Only if a request reaches that endpoint. Today none do — see below |
| **2 — OpenRouter** | The routing platform and its contract | Always |
| **3 — Our stack** | `LLM::Turn` → `ruby_llm 1.16` → OpenRouter → a backend | This is the truth |

Claims are tagged **[doc]** (official documentation), **[code]** (read in the installed
gem), **[measured]** (probed against the live endpoint, 2026-08-06) or **[decision]**
(a choice we made).

## The path

**[code]** `LLM::Turn` builds every turn — production's `ChatStreamJob` and the AMG
runner alike — and reaches the model only through `ruby_llm 1.16`'s OpenRouter provider.
Model id: `deepseek/deepseek-v4-pro`. **[measured]** Upstream it resolves to the dated
build `deepseek-v4-pro-20260423`.

### The DeepSeek native endpoint is not in our pool

This single fact defuses most of Layer 1, so it is worth stating precisely.

**[measured]** A request from this account sees **17 candidate endpoints**, and none of
them is DeepSeek's own. Pinning `provider: {only: ["deepseek"]}` returns
`404 — "No endpoints available matching your guardrail restrictions and data policy"`,
while a deliberately invalid slug returns a *different* error
(`"No allowed providers are available for the selected model"`). The slug therefore
resolves and is being filtered out, not mistyped. Passing `data_collection: "allow"` on
the request does **not** restore it, so the exclusion is an account-level privacy or
guardrail setting, not something a request can loosen.

> **Hazard.** This is a setting, not a law. If the OpenRouter account's privacy
> configuration is ever relaxed, the native endpoint re-enters the pool and every Layer 1
> rule below starts applying — silently, with no code change and no deploy.

## Sampling and temperature

- **[doc, Layer 1]** On the native API, thinking mode "does not support the
  `temperature`, `top_p`, `presence_penalty`, or `frequency_penalty` parameters… setting
  these parameters will not trigger an error but will also have no effect."
- **[measured, Layer 3] This does not apply to us.** The endpoint that enforces it is
  unreachable (above); an earlier measurement in this project found a ~16× difference in
  reasoning-trace length between temperature 0 and 2 with thinking at its default; and
  **[code]** `ruby_llm` passes `temperature` through untouched for `deepseek/*` — its
  normalizer only rewrites `o<n>`, `gpt-5` and `-search` models.
- **[doc, Layer 1]** The native API's default is `temperature = 1.0`, with a per-use-case
  table: Coding/Math `0.0`, Data analysis `1.0`, General conversation `1.3`, Translation
  `1.3`, Creative writing `1.5`.
- **[doc, Layer 1]** The model card recommends `temperature = 1.0, top_p = 1.0` — but
  explicitly *for local deployment*, which is not our access path.
- **[decision]** FitMeal runs at `0.1`. No source recommends that value directly; the
  reason is in `LLM::Turn` — this agent operates the user's data rather than writing
  prose, and the harness needs the sampling held still.

## Thinking / reasoning

- **[doc, Layer 1]** Thinking is **on by default**, at effort `high`. It is not opt-in.
- **[doc, Layer 1]** With `tools` present the model must emit its complete reasoning
  *before* any tool call — it never interleaves partial reasoning and a call.
- **[doc, Layer 1]** With `tools` present, reasoning is retained for **every** prior
  turn (`drop_thinking` is automatically disabled). Context grows faster than the visible
  transcript suggests.
- **[doc, Layer 1]** For V4-Pro the requested effort `low` is remapped to `high`;
  `high`→`high`, `max`→`max`. The docs note this mapping was due to change **"early
  August 2026"** — i.e. now. **Re-verify before relying on it.**
- **[doc, Layer 2]** OpenRouter exposes `reasoning`, `reasoning_effort` and
  `include_reasoning` on every backend; `high` and `xhigh` are supported, `xhigh` mapping
  to max.
- **[code, Layer 3]** FitMeal never calls `with_thinking`, so **no `reasoning_effort` is
  sent** and each backend's default applies. Reasoning does come back and is persisted to
  `messages.thinking_text`. Setting an effort explicitly is an open, unexplored lever.

### The 400 rule, and why it never fires here

- **[doc, Layer 1]** "For requests carrying the `tools` parameter, the
  `reasoning_content` must be fully passed back to the API in all subsequent requests…
  the API will return a 400 error."
- **[code + measured, Layer 3] Already satisfied, twice over.** `ruby_llm` sends the
  reasoning back as *both* `reasoning` and `reasoning_content` on every assistant message
  (`providers/openai/chat.rb#format_thinking`) and rebuilds it from the `thinking_text`
  column, so it survives a reload between production turns. Seven two-turn conversations
  through the real 14-tool loop produced **zero 400s**. And the only endpoint documented
  to enforce the rule is not in our pool.

## Tool calling

- **[doc, Layers 1+2]** Standard OpenAI schema: `{type: "function", function: {name,
  description, parameters}}`.
- **[doc, Layer 2]** `tools` must be sent on **every** request of a multi-turn loop so
  the router can validate the schema each time. **[code]** `ruby_llm` rebuilds the whole
  payload per call, so this holds automatically.
- **[doc, Layer 1]** Internally the model emits calls in a proprietary format (DSML), and
  parallel tool *results* are matched to calls **positionally**, not by id. The reference
  parser "does not attempt to correct or recover from malformed output".
- **[measured, Layer 3]** Across 27 tool-calling requests with the real 14-tool schema:
  the correct tool 27/27, arguments parseable 27/27, and across the 14 replies that
  contained actual text, **zero DSML or `<think>` leakage**. The translation layer is
  clean on the backends we use.
- **[doc, Layer 1]** Strict function-calling mode requires *every* property to be
  `required` and `additionalProperties: false`. FitMeal's tools are deliberately built on
  optional parameters, so strict mode is **incompatible by design** — not merely unused.
- **[doc, Layer 2]** `parallel_tool_calls` defaults to true. **[code]** `ruby_llm` omits
  the field unless `calls:` is passed, so the backend default stands.

## Routing — the part that needed measuring

`deepseek/deepseek-v4-pro` is one id over ~18 engines that differ in **quantization**
(unquantized, fp8, fp4), context window and output cap. They are not interchangeable.

- **[measured]** With `tools` in the payload, StreamLake served **27/27** requests across
  two separate windows — a strong preference, consistent with OpenRouter's documented
  "Exacto" ordering by Tool Call Error Rate, but not a contract.
- **[measured]** Without `tools`, the router **switched mid-burst**: 16 identical calls
  went 9 to GMICloud, then 7 to StreamLake.
- **[measured] Backends answer differently.** Pinned to StreamLake the agent reported
  daily totals as a markdown table 3 times out of 3; pinned to Parasail, as prose 3 out
  of 3 — same prompt, same temperature. Both were factually correct.
- **[decision]** `LLM::Turn::PROVIDER_ORDER = %w[streamlake parasail]`, with fallbacks
  **left on**: an outage should cost availability, not answers. The risk we refuse is a
  *silent* swap, not a swap — so `LLM::Turn` also sends `X-OpenRouter-Metadata: enabled`
  and AMG stamps the served backend into every run.
- **[doc, Layer 2]** The `provider` object accepts `order`, `only`, `ignore`,
  `allow_fallbacks`, `require_parameters`, `sort`, `quantizations` and `data_collection`.

## Context and output limits

- **[doc, Layer 1]** 1,048,576 tokens of context, 384K max output.
- **[doc, Layer 2]** Per backend it varies: context from 262,144 (DigitalOcean, BaseTen)
  to 1,048,576; **max output from 16,384 (DeepInfra) to 1,048,576** (Parasail, CoreWeave).
- **Hazard, [not measured]** DeepInfra's 16,384-token output cap, combined with
  thinking-on-by-default and a 14-tool loop, is a plausible truncation risk. Every attempt
  to probe it returned 429 (`engine_overloaded`), so it remains unverified. It is not in
  `PROVIDER_ORDER`, but fallbacks could still reach it — which is exactly what the
  `served by` stamp is for.

## Structured output and JSON

FitMeal does not use structured output on the agent path. Recorded for the day it might:

- **[doc, Layer 2]** `response_format` is supported by all backends, but
  `structured_outputs` (strict JSON Schema) only by a subset, and support is determined
  **per endpoint, not per model**. Strict compliance "is not guaranteed on every
  endpoint" — some backends treat the schema as a strong hint.
- **[doc, Layer 1]** Native `json_object` mode requires the literal word "json" in the
  system or user prompt plus an example of the desired shape, and "may occasionally
  return empty content" — any consumer needs a retry or fallback.

## Cost and caching

- **[doc, Layer 2]** $0.435 per 1M input tokens, $0.87 per 1M output.
- **[doc, Layer 1]** A cache **hit** is billed at $0.003625 per 1M input — roughly
  **1/120th** of a miss.
- **[decision]** The system prompt is `base.md` (stable) followed by the live `## Context`
  block (changes daily). That order is what makes the prefix cache hit; inverting it would
  raise the cost of every turn of every conversation.

## Re-verifying this document

The cheap checks, in order of how often they change:

1. **Which backends can serve us** — send any request with
   `X-OpenRouter-Metadata: enabled` and read `openrouter_metadata.endpoints.available`.
   Any AMG run already prints the selected one on its `Context:` line.
2. **Per-backend limits and parameters** —
   `https://openrouter.ai/api/v1/models/deepseek/deepseek-v4-pro/endpoints`.
3. **The effort remapping and thinking rules** —
   `https://api-docs.deepseek.com/guides/thinking_mode/` (flagged above as due to change).
