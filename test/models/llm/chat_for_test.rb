require "test_helper"

module LLM
  class ChatForTest < ActiveSupport::TestCase
    test "creates the user's chat for today on first call" do
      chat = LLM::ChatFor.call(users(:one))

      assert_equal users(:one), chat.user
      assert_equal Date.current, chat.generated_on
    end

    test "returns the same chat on repeated calls for the same day" do
      first = LLM::ChatFor.call(users(:one))
      second = LLM::ChatFor.call(users(:one))

      assert_equal first.id, second.id
    end

    test "creates a distinct chat for a different day" do
      today = LLM::ChatFor.call(users(:one))
      yesterday = LLM::ChatFor.call(users(:one), Date.current - 1)

      assert_not_equal today.id, yesterday.id
    end

    test "scopes the chat to the given user" do
      one = LLM::ChatFor.call(users(:one))
      two = LLM::ChatFor.call(users(:two))

      assert_not_equal one.id, two.id
      assert_equal users(:two), two.user
    end
  end
end
