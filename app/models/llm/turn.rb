module LLM
  # One agent turn, defined in ONE place. The streaming Job and the AMG test
  # harness both drive completions, and both must run an *identical* turn — same
  # model, temperature, provider order, instructions and tools — or the harness
  # would be testing something production never does. So the definition of "a turn"
  # lives here; the callers only differ in what they *observe*:
  #
  #   Job     — passes a chunk block, streams the answer to the browser.
  #   Runner  — registers its own before_tool_call / after_tool_result / after_message
  #             callbacks on the chat (once per scenario) and captures the tool
  #             sequence and which backend replied.
  #
  # Neither redefines the chain. Add a tool, bump the temperature, change the model
  # resolution — both get it, with no copy to keep in sync.
  class Turn
    extend Callable

    # Low temperature: this agent operates the user's data, it doesn't write prose
    # — we want consistency, not creative variance. It is only half of what makes
    # a changed answer readable as signal, though: sampling is not the only thing
    # that moves between two runs (see PROVIDER_ORDER).
    DEFAULT_TEMPERATURE = 0.1

    # `deepseek/deepseek-v4-pro` is not one engine. OpenRouter serves that id from
    # ~18 backends that differ in quantization, context window and output cap, and
    # they do not answer alike: pinned to StreamLake the agent reported totals as a
    # markdown table 3 times out of 3, pinned to Parasail as prose 3 out of 3, same
    # prompt and same temperature (measured 2026-08-06). Left to itself the router
    # also switches mid-burst — 16 identical calls went 9 to one backend and 7 to
    # another. Naming an order makes the engine a decision instead of a draw.
    #
    # Fallbacks stay ON: a provider outage should cost availability, not answers.
    # That leaves a real substitution possible, which is exactly why the header
    # below exists — the risk we refuse is a SILENT swap, not a swap.
    PROVIDER_ORDER = %w[streamlake parasail].freeze

    # Makes OpenRouter report which backend actually served each call, under
    # `openrouter_metadata`. AMG stamps it into the run: without it a diagnostic
    # header names a router, not an engine, and two diagnostics from different
    # months cannot be compared even in principle.
    METADATA_HEADER = { "X-OpenRouter-Metadata" => "enabled" }.freeze

    def initialize(chat, model: LLM::ModelConfig.default_id, temperature: DEFAULT_TEMPERATURE)
      @chat = chat
      @model = model
      @temperature = temperature
    end

    # Runs the completion — ruby_llm's full tool-calling loop lives inside
    # `complete`. Streamed content chunks are yielded to the optional block.
    def call(&on_chunk)
      # with_model FIRST: it resolves the model, which `to_llm` (built by
      # with_instructions / with_tools) needs — otherwise the chat has no model.
      @chat
        .with_model(@model)
        .with_temperature(@temperature)
        .with_instructions(LLM::Instructions.call(@chat.user))
        .with_tools(*LLM::Tools.all)
        .with_params(provider: { order: PROVIDER_ORDER })
        .with_headers(**METADATA_HEADER)
        .complete(&on_chunk)
    end
  end
end
