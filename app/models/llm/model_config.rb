module LLM
  # Which OpenRouter models the agent runs on, and the default. Rotate by editing
  # here. Cost and capabilities are NOT hand-maintained: ruby_llm's model registry
  # (the `models` table, populated from its catalog) already carries the model's
  # listed pricing, so `message.cost` / `chat.cost` come for free once a model
  # resolves. (See the note in the plan: for OpenRouter that price is the catalog's
  # listed figure, an estimate — not the exact per-call routed provider price.)
  module ModelConfig
    # OpenRouter ids (provider-prefixed). All present in ruby_llm's catalog.
    ROTATION = %w[
      deepseek/deepseek-v4-pro
    ].freeze

    # Rotating the model does NOT rotate `LLM::Turn::PROVIDER_ORDER`: those slugs name
    # backends of *this* id, so pointing DEFAULT_ID elsewhere — or passing
    # `amg:run MODEL=…` — silently makes the order inert and the engine a draw again.
    # The run's `served by` stamp still reports the truth. See docs/deepseek-v4-pro.md.
    DEFAULT_ID = "deepseek/deepseek-v4-pro"

    # The agent's model is text-only. Reading a nutrition label needs a model that
    # *sees* the page — the two-column layout and the indented sub-rows are what
    # tell "of which sugars" apart from "carbohydrate" — so
    # Food::ExtractFromPhotos runs its own one-shot call on this one instead.
    VISION_DEFAULT_ID = "google/gemini-2.5-flash"

    def self.default_id = DEFAULT_ID
    def self.vision_default_id = VISION_DEFAULT_ID
    def self.rotation = ROTATION
    def self.known?(model_id) = ROTATION.include?(model_id)
  end
end
