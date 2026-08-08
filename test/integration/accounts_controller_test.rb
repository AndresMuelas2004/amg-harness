require "test_helper"

class AccountsControllerTest < ActionDispatch::IntegrationTest
  test "deletes the account and signs out when the email matches" do
    user = users(:one)
    sign_in_as user

    delete account_path, params: { email_address: user.email_address }

    assert_redirected_to new_registration_path
    assert_not User.exists?(user.id)
    assert_empty cookies["session_id"]
  end

  test "keeps the account when the email does not match" do
    user = users(:one)
    sign_in_as user

    delete account_path, params: { email_address: "wrong@example.com" }

    assert_redirected_to settings_path
    assert User.exists?(user.id)
  end

  test "requires authentication" do
    delete account_path, params: { email_address: "one@example.com" }

    assert_redirected_to new_registration_path
  end
end
