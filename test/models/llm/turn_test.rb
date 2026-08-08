require "test_helper"

module LLM
  class TurnTest < ActiveSupport::TestCase
    teardown { Current.reset }

    # The fluent chain is stubbed on the chat (no network, no key); we assert Turn
    # configures the turn the way both the Job and the harness rely on.

    test "sets a low default temperature, the model, instructions and the tools" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      Current.user = chat.user
      seen = capture_chain(chat)

      LLM::Turn.call(chat)

      assert_equal LLM::Turn::DEFAULT_TEMPERATURE, seen[:temperature]
      assert_equal LLM::ModelConfig.default_id, seen[:model]
      assert_includes seen[:instructions], "FitMeal"
      assert_equal LLM::Tools.all, seen[:tools]
    end

    # The engine is part of the turn, not an accident of routing: one OpenRouter id
    # is served by ~18 backends that answer the same prompt differently, so a run
    # that does not name one — and does not record which one replied — cannot be
    # compared with another.
    test "names the provider order and asks OpenRouter which backend served the call" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      Current.user = chat.user
      seen = capture_chain(chat)

      LLM::Turn.call(chat)

      assert_equal LLM::Turn::PROVIDER_ORDER, seen[:params].dig(:provider, :order)
      assert_equal "enabled", seen[:headers]["X-OpenRouter-Metadata"]
    end

    test "an explicit model overrides the default" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      Current.user = chat.user
      seen = capture_chain(chat)

      LLM::Turn.call(chat, model: "anthropic/claude-haiku-4.5")

      assert_equal "anthropic/claude-haiku-4.5", seen[:model]
    end

    test "yields streamed chunks to the caller's block" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      Current.user = chat.user
      capture_chain(chat, chunks: [ chunk("Hola"), chunk(" mundo") ])

      streamed = []
      LLM::Turn.call(chat) { |c| streamed << c.content }

      assert_equal [ "Hola", " mundo" ], streamed
    end

    private

    # Records what the fluent chain is called with and drives `complete` from a
    # scripted list of chunks — no LLM, no key.
    def capture_chain(chat, chunks: [])
      seen = {}
      chat.define_singleton_method(:with_model) { |m| seen[:model] = m; self }
      chat.define_singleton_method(:with_temperature) { |t| seen[:temperature] = t; self }
      chat.define_singleton_method(:with_instructions) { |i| seen[:instructions] = i; self }
      chat.define_singleton_method(:with_tools) { |*t| seen[:tools] = t; self }
      chat.define_singleton_method(:with_params) { |**p| seen[:params] = p; self }
      chat.define_singleton_method(:with_headers) { |**h| seen[:headers] = h; self }
      chat.define_singleton_method(:complete) { |&block| chunks.each { |c| block&.call(c) }; nil }
      seen
    end

    def chunk(text)
      Struct.new(:content).new(text)
    end
  end
end
