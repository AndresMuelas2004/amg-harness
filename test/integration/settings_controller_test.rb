require "test_helper"

class SettingsControllerTest < ActionDispatch::IntegrationTest
  test "shows settings when authenticated" do
    sign_in_as users(:one)

    get settings_path

    assert_response :success
  end

  test "requires authentication" do
    get settings_path

    assert_redirected_to new_registration_path
  end

  test "offers change password for a password account" do
    sign_in_as users(:one)

    get settings_path

    assert_select "a[href=?]", edit_password_change_path
  end

  test "hides change password for a google-only account" do
    sign_in_as users(:three)

    get settings_path

    assert_select "a[href=?]", edit_password_change_path, false
  end

  test "updates the language and persists it" do
    user = users(:one)
    sign_in_as user

    patch settings_path, params: { user: { language: "en" } }

    assert_redirected_to settings_path
    assert_equal "en", user.reload.language
  end

  test "changing the language changes the locale on the next request" do
    user = users(:one)
    sign_in_as user

    patch settings_path, params: { user: { language: "en" } }
    get root_path

    assert_select ".hub-card--goal .hub-card__title", text: I18n.t("home.goal.title", locale: :en)
  end

  test "rejects an unsupported language and changes nothing" do
    user = users(:one)
    sign_in_as user

    patch settings_path, params: { user: { language: "fr" } }

    assert_response :unprocessable_entity
    assert_equal "es", user.reload.language
  end
end
