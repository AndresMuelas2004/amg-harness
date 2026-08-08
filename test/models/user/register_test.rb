require "test_helper"

class User::RegisterTest < ActiveSupport::TestCase
  test "creates and returns a persisted user with valid attributes" do
    user = nil
    assert_difference -> { User.count }, 1 do
      user = User::Register.call(email_address: "fresh@example.com", password: "password123", password_confirmation: "password123")
    end
    assert_predicate user, :persisted?
  end

  test "does not create a user with a duplicate email" do
    user = nil
    assert_no_difference -> { User.count } do
      user = User::Register.call(email_address: users(:one).email_address, password: "password123", password_confirmation: "password123")
    end
    assert_not user.persisted?
  end

  test "does not create a user with a short password" do
    user = nil
    assert_no_difference -> { User.count } do
      user = User::Register.call(email_address: "fresh@example.com", password: "short", password_confirmation: "short")
    end
    assert_not user.persisted?
  end

  test "does not create a user when the confirmation does not match" do
    user = nil
    assert_no_difference -> { User.count } do
      user = User::Register.call(email_address: "fresh@example.com", password: "password123", password_confirmation: "different1")
    end
    assert_not user.persisted?
  end
end
