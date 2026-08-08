require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "requires authentication" do
    get root_path

    assert_redirected_to new_registration_path
  end

  test "shows the hub when authenticated" do
    sign_in_as users(:one)

    get root_path

    assert_response :success
    assert_select "h1.greet__title", text: I18n.t("home.show.title")
    assert_select ".hub-card--goal"
  end

  test "links each section from the hub" do
    sign_in_as users(:one)

    get root_path

    assert_select "a.hub-card[href=?]", theory_path
    assert_select "a.hub-card[href=?]", profile_path
    assert_select "a.hub-card[href=?]", foods_path
    assert_select "a.hub-card[href=?]", diary_path
    assert_select "a.hub-card--agent[href=?]", agent_path
  end

  test "orders the hub cards by usage frequency" do
    sign_in_as users(:one)

    get root_path

    assert_equal [ theory_path, profile_path, foods_path, diary_path, edit_training_profile_path ],
      css_select("a.hub-card--link").map { |card| card["href"] }
  end

  test "has no top app bar" do
    sign_in_as users(:one)

    get root_path

    assert_select ".topbar", false
  end

  test "renders without a bottom bar" do
    sign_in_as users(:one)

    get root_path

    assert_select ".bottom-bar", false
  end

  test "shows the current goal when one is set" do
    user = users(:one)
    user.update!(goal: "cut")
    sign_in_as user

    get root_path

    assert_select ".hub-card--goal .hub-card__sub",
      text: I18n.t("home.goal.current", goal: I18n.t("home.goals.cut"))
    assert_select ".goal-opt--active .goal-opt__label", text: I18n.t("home.goals.cut")
  end

  test "prompts to choose a goal when none is set" do
    sign_in_as users(:one)

    get root_path

    assert_select ".hub-card--goal .hub-card__sub", text: I18n.t("home.goal.none")
    assert_select ".goal-opt--active", false
  end
end
