require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "is valid with an email and an 8+ character password" do
    user = User.new(email_address: "fresh@example.com", password: "password123", password_confirmation: "password123")
    assert_predicate user, :valid?
  end

  test "requires a password on create" do
    user = User.new(email_address: "fresh@example.com")
    assert_predicate user, :invalid?
    assert_predicate user.errors[:password], :any?
  end

  test "rejects a password shorter than 8 characters" do
    user = User.new(email_address: "fresh@example.com", password: "short", password_confirmation: "short")
    assert_predicate user, :invalid?
    assert_predicate user.errors[:password], :any?
  end

  test "rejects a mismatched password confirmation" do
    user = User.new(email_address: "fresh@example.com", password: "password123", password_confirmation: "different1")
    assert_predicate user, :invalid?
    assert_predicate user.errors[:password_confirmation], :any?
  end

  test "rejects a duplicate email" do
    user = User.new(email_address: users(:one).email_address, password: "password123", password_confirmation: "password123")
    assert_predicate user, :invalid?
    assert_predicate user.errors[:email_address], :any?
  end

  test "rejects a malformed email" do
    user = User.new(email_address: "not-an-email", password: "password123", password_confirmation: "password123")
    assert_predicate user, :invalid?
    assert_predicate user.errors[:email_address], :any?
  end

  test "defaults the language to spanish" do
    assert_equal "es", User.new.language
  end

  test "rejects an unsupported language" do
    user = users(:one)
    user.language = "fr"
    assert_predicate user, :invalid?
    assert_predicate user.errors[:language], :any?
  end

  test "accepts optional profile data" do
    user = users(:one)

    assert user.update(name: "Mario", sex: "female", height_cm: 165,
                       weight_kg: 60.5, date_of_birth: Date.new(1990, 1, 1), goal: "cut")
  end

  test "rejects an unknown sex" do
    user = users(:one)
    user.sex = "unknown"

    assert_predicate user, :invalid?
    assert_predicate user.errors[:sex], :any?
  end

  test "rejects a negative height" do
    user = users(:one)
    user.height_cm = -1

    assert_predicate user, :invalid?
    assert_predicate user.errors[:height_cm], :any?
  end

  test "rejects a future date of birth" do
    user = users(:one)
    user.date_of_birth = Date.current + 1

    assert_predicate user, :invalid?
    assert_predicate user.errors[:date_of_birth], :any?
  end

  test "rejects an unknown goal" do
    user = users(:one)
    user.goal = "shred"

    assert_predicate user, :invalid?
    assert_predicate user.errors[:goal], :any?
  end
end
