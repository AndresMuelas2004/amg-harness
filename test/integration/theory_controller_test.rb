require "test_helper"

class TheoryControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:one) }

  test "requires authentication" do
    sign_out

    get theory_path

    assert_redirected_to new_registration_path
  end

  test "index lists the three approaches" do
    get theory_path

    assert_response :success
    assert_select "a.hub-card", 3
    assert_select ".hub-card__title", text: I18n.t("home.goals.cut")
    assert_select ".hub-card__title", text: I18n.t("home.goals.bulk")
    assert_select ".hub-card__title", text: I18n.t("home.goals.balanced")
  end

  test "flags the approach matching the current goal" do
    users(:one).update!(goal: "cut")

    get theory_path

    assert_select ".theory-badge", text: I18n.t("theory.index.your_goal")
  end

  test "shows no goal flag when none is set" do
    get theory_path

    assert_select ".theory-badge", false
  end

  test "renders an approach document" do
    get theory_approach_path("cut")

    assert_response :success
    assert_select "article.prose h1"
  end

  test "renders document tables through the sanitizer" do
    get theory_approach_path("balanced")

    assert_response :success
    assert_select "article.prose table"
  end

  test "an unknown approach redirects to the index" do
    get theory_approach_path("keto")

    assert_redirected_to theory_path
    assert_equal I18n.t("theory.show.not_found"), flash[:alert]
  end
end
