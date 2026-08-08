require "test_helper"

module LLM
  class ChatStreamJobTest < ActiveSupport::TestCase
    teardown { Current.reset }

    # The turn's fluent chain (built by LLM::Turn) is stubbed on the chat and the
    # model call is replaced with a singleton `complete` (no network, no key);
    # broadcasts render for real against the test cable adapter, so these also
    # exercise the streaming partials.

    test "acts as the chat's user during the turn and resets Current afterwards" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      stub_fluent_chain(chat)
      one_chunk = chunk("Hola")
      during = nil
      chat.define_singleton_method(:complete) do |&block|
        during = Current.user
        block.call(one_chunk)
        nil
      end

      LLM::ChatStreamJob.new.perform(chat)

      assert_equal users(:one), during
      assert_nil Current.user
    end

    test "streams a turn to completion without raising" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      stub_fluent_chain(chat)
      one_chunk = chunk("Hola")
      chat.define_singleton_method(:complete) { |&block| block.call(one_chunk); nil }

      assert_nothing_raised { LLM::ChatStreamJob.new.perform(chat) }
      assert_nil Current.user
    end

    test "recovers from any error (not just RubyLLM errors) and resets Current" do
      chat = users(:one).chats.create!(generated_on: Date.current)
      stub_fluent_chain(chat)
      # A non-RubyLLM error (like the real model-resolution bug) must still be
      # caught, so the user is informed and the thinking indicator stops.
      chat.define_singleton_method(:complete) { |&_block| raise "boom" }

      assert_nothing_raised { LLM::ChatStreamJob.new.perform(chat) }
      assert_nil Current.user
    end

    private

    def stub_fluent_chain(chat)
      chat.define_singleton_method(:with_instructions) { |*| self }
      chat.define_singleton_method(:with_tools) { |*| self }
      chat.define_singleton_method(:with_model) { |*| self }
      chat.define_singleton_method(:with_temperature) { |*| self }
      chat.define_singleton_method(:with_params) { |**| self }
      chat.define_singleton_method(:with_headers) { |**| self }
    end

    def chunk(text)
      Struct.new(:content).new(text)
    end
  end
end
