require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "new is available without a session" do
    get new_registration_path

    assert_response :success
    assert_select "h2.auth__title", text: I18n.t("registrations.new.title")
  end

  test "unauthenticated visitors land on registration" do
    get root_path

    assert_redirected_to new_registration_path
  end

  test "creates a user and signs in with valid data" do
    assert_difference -> { User.count }, 1 do
      post registration_path, params: { user: {
        email_address: "new@example.com", password: "password123", password_confirmation: "password123"
      } }
    end

    assert cookies[:session_id].present?
    assert_redirected_to root_path
  end

  test "rejects a duplicate email and creates nothing" do
    assert_no_difference -> { User.count } do
      post registration_path, params: { user: {
        email_address: users(:one).email_address, password: "password123", password_confirmation: "password123"
      } }
    end

    assert_response :unprocessable_entity
    assert_select ".banner--error", text: I18n.t("registrations.new.error_banner")
    assert_select ".field--error"
  end

  test "rejects a short password and creates nothing" do
    assert_no_difference -> { User.count } do
      post registration_path, params: { user: {
        email_address: "new@example.com", password: "short", password_confirmation: "short"
      } }
    end

    assert_response :unprocessable_entity
    assert_select ".field--error"
  end
end
