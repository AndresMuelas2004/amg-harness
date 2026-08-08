RubyLLM.configure do |config|
  # We reach every model through OpenRouter (one key, rotate models by string).
  # Key from ENV, falling back to credentials (same pattern as Google OAuth).
  config.openrouter_api_key = ENV.fetch("OPENROUTER_API_KEY") do
    Rails.application.credentials.dig(:openrouter, :api_key)
  end

  # No global default model: the agent picks its model explicitly per call (see
  # LLM::ModelConfig), so a chat carries no model until it first talks. Leaving
  # this unset also means creating/persisting a chat never triggers model
  # resolution — so no API key is needed just to store one, and each message
  # records its own model at call time (better for cost tracking while rotating).
  config.default_model = nil

  # Association-based acts_as API (Chat/Message/ToolCall ↔ the `models` registry).
  config.use_new_acts_as = true
end
