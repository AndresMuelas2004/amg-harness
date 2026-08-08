require "test_helper"

class ChatTest < ActiveSupport::TestCase
  test "is valid with a user and a generated_on" do
    chat = users(:one).chats.new(generated_on: Date.current)

    assert_predicate chat, :valid?
  end

  test "requires a generated_on" do
    chat = users(:one).chats.new(generated_on: nil)

    assert_predicate chat, :invalid?
    assert_predicate chat.errors[:generated_on], :any?
  end

  test "allows only one chat per user per day" do
    users(:one).chats.create!(generated_on: Date.current)
    duplicate = users(:one).chats.new(generated_on: Date.current)

    assert_predicate duplicate, :invalid?
    assert_predicate duplicate.errors[:generated_on], :any?
  end

  test "the same day is free for a different user" do
    users(:one).chats.create!(generated_on: Date.current)
    other = users(:two).chats.new(generated_on: Date.current)

    assert_predicate other, :valid?
  end
end
