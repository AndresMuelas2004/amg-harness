require "test_helper"

class SectionsTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "diary renders under the shell" do
    get diary_path

    assert_response :success
    assert_select ".topbar__title", text: I18n.t("diary.show.title")
    assert_select ".sidebar"
  end

  test "foods renders under the shell" do
    get foods_path

    assert_response :success
    assert_select ".topbar__title", text: I18n.t("foods.index.title")
  end

  test "theory renders under the shell" do
    get theory_path

    assert_response :success
    assert_select ".topbar__title", text: I18n.t("theory.index.title")
  end

  test "profile renders under the shell" do
    get profile_path

    assert_response :success
    assert_select ".topbar__title", text: I18n.t("profiles.show.title")
  end

  test "settings renders under the shell" do
    get settings_path

    assert_response :success
    assert_select ".topbar__title", text: I18n.t("settings.show.title")
  end

  test "the active section is marked in the nav" do
    get diary_path

    assert_select "a.nav-link--active .nav-link__label", text: I18n.t("nav.diary")
  end

  test "a section leads back to home" do
    get diary_path

    assert_select ".topbar__btn[href=?]", root_path
  end

  test "a section docks the agent launcher" do
    get diary_path

    assert_select "a.agent-dock__btn[href=?]", agent_path
  end

  test "a detail screen docks the agent launcher too" do
    get new_food_path

    assert_select "a.agent-dock__btn[href=?]", agent_path
  end

  test "home carries its own agent card instead of the dock" do
    get root_path

    assert_select ".agent-dock", false
  end

  test "the agent screen does not dock a shortcut to itself" do
    get agent_path

    assert_select ".agent-dock", false
  end

  test "the bottom bar is gone" do
    get diary_path

    assert_select ".bottom-bar", false
  end

  test "sections require authentication" do
    sign_out

    get diary_path

    assert_redirected_to new_registration_path
  end
end
