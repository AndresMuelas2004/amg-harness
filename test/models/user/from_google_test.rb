require "test_helper"

class User::FromGoogleTest < ActiveSupport::TestCase
  test "creates a new user and identity for an unknown google account" do
    user = nil
    assert_difference [ -> { User.count }, -> { Identity.count } ], 1 do
      user = User::FromGoogle.call(auth(uid: "g-new", email: "new@example.com"))
    end
    assert_predicate user, :persisted?
    assert_equal "new@example.com", user.email_address
  end

  test "links the identity to an existing user when the email matches" do
    existing = users(:one)
    user = nil
    assert_no_difference -> { User.count } do
      assert_difference -> { Identity.count }, 1 do
        user = User::FromGoogle.call(auth(uid: "g-link", email: existing.email_address))
      end
    end
    assert_equal existing, user
  end

  test "returns the same user for a returning identity" do
    first = User::FromGoogle.call(auth(uid: "g-return", email: "return@example.com"))

    again = nil
    assert_no_difference [ -> { User.count }, -> { Identity.count } ] do
      again = User::FromGoogle.call(auth(uid: "g-return", email: "return@example.com"))
    end
    assert_equal first, again
  end

  private
    def auth(uid:, email:)
      OmniAuth::AuthHash.new(provider: "google_oauth2", uid: uid, info: { email: email })
    end
end
