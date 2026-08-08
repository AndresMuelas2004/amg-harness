require "test_helper"

class OmniauthCallbacksControllerTest < ActionDispatch::IntegrationTest
  setup { OmniAuth.config.test_mode = true }

  teardown do
    OmniAuth.config.test_mode = false
    OmniAuth.config.mock_auth[:google_oauth2] = nil
  end

  test "the google callback signs in and redirects" do
    OmniAuth.config.mock_auth[:google_oauth2] =
      OmniAuth::AuthHash.new(provider: "google_oauth2", uid: "cb-1", info: { email: "cb@example.com" })

    assert_difference -> { User.count }, 1 do
      get "/auth/google_oauth2/callback"
    end

    assert cookies[:session_id].present?
    assert_redirected_to root_path
  end

  test "a failed google auth redirects to sign in with an alert" do
    get "/auth/failure"

    assert_redirected_to new_session_path
    follow_redirect!
    assert_select ".banner--error", text: I18n.t("auth.google_failure")
  end
end
