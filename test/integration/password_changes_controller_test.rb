require "test_helper"

class PasswordChangesControllerTest < ActionDispatch::IntegrationTest
  test "shows the form for a password account" do
    sign_in_as users(:one)

    get edit_password_change_path

    assert_response :success
  end

  test "is unavailable for a google-only account" do
    sign_in_as users(:three)

    get edit_password_change_path

    assert_redirected_to settings_path
  end

  test "requires authentication" do
    get edit_password_change_path

    assert_redirected_to new_registration_path
  end

  test "changes the password when the current password is correct" do
    user = users(:one)
    sign_in_as user

    patch password_change_path, params: { user: {
      current_password: "password", password: "newpassword123", password_confirmation: "newpassword123"
    } }

    assert_redirected_to settings_path
    assert user.reload.authenticate("newpassword123")
  end

  test "rejects an incorrect current password and changes nothing" do
    user = users(:one)
    sign_in_as user

    patch password_change_path, params: { user: {
      current_password: "wrongpassword", password: "newpassword123", password_confirmation: "newpassword123"
    } }

    assert_response :unprocessable_entity
    assert_not user.reload.authenticate("newpassword123")
    assert user.reload.authenticate("password")
  end

  test "rejects a mismatched confirmation and changes nothing" do
    user = users(:one)
    sign_in_as user

    patch password_change_path, params: { user: {
      current_password: "password", password: "newpassword123", password_confirmation: "different1"
    } }

    assert_response :unprocessable_entity
    assert user.reload.authenticate("password")
  end
end
