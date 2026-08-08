require "test_helper"

class LocaleTest < ActionDispatch::IntegrationTest
  test "uses the signed-in user's saved language" do
    user = users(:one)
    user.update!(language: "en")
    sign_in_as user

    get root_path

    assert_select ".hub-card--goal .hub-card__title", text: I18n.t("home.goal.title", locale: :en)
  end

  test "falls back to the browser language when signed out" do
    get new_registration_path, headers: { "HTTP_ACCEPT_LANGUAGE" => "en-US,en;q=0.9" }

    assert_select "h2.auth__title", text: I18n.t("registrations.new.title", locale: :en)
  end

  test "defaults to spanish without a user or a usable header" do
    get new_registration_path

    assert_select "h2.auth__title", text: I18n.t("registrations.new.title", locale: :es)
  end
end
