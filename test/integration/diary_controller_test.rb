require "test_helper"

class DiaryControllerTest < ActionDispatch::IntegrationTest
  test "shows only the signed-in user's entries for the day" do
    sign_in_as users(:one)

    get diary_path

    assert_response :success
    assert_select ".entry", count: 2
    assert_select "h3", text: meal_entries(:today_lunch).title
    assert_select "h3", text: meal_entries(:others_today).title, count: 0
  end

  test "orders the day by meal type" do
    sign_in_as users(:one)

    get diary_path

    titles = css_select(".entry h3").map { |node| node.text.strip }
    assert_equal [ meal_entries(:today_breakfast).title, meal_entries(:today_lunch).title ], titles
  end

  test "the day list highlights a meal's inline references" do
    sign_in_as users(:one)

    get diary_path

    # today_lunch links salmon over "Salmón" (chars 0..5 of the title).
    assert_select ".entry h3 span.ref", text: "Salmón"
  end

  test "a day with nothing shows the empty state" do
    sign_in_as users(:one)

    get diary_path(date: "2020-01-01")

    assert_response :success
    assert_select ".day-empty"
    assert_select ".entry", count: 0
  end

  test "offers a quick-add form for the shown day" do
    sign_in_as users(:one)

    get diary_path(date: "2026-07-04")

    assert_select "form.quick-add textarea.canvas__input[name=?]", "meal_entry[title]"
    assert_select "form.quick-add input[type=hidden][name=date][value=?]", "2026-07-04"
  end

  test "requires authentication" do
    get diary_path

    assert_redirected_to new_registration_path
  end

  test "the day view opens the calendar from the topbar" do
    sign_in_as users(:one)

    get diary_path

    assert_select ".topbar__actions a[href=?]", diary_calendar_path
  end

  test "the calendar highlights today in the current month" do
    sign_in_as users(:one)

    get diary_calendar_path

    assert_response :success
    assert_select "a.cal__day--today[href=?]", diary_path(date: Date.current.iso8601)
  end

  test "the calendar marks and links a day that has meals" do
    sign_in_as users(:one)

    get diary_calendar_path

    assert_select "a.cal__day--logged[href=?]", diary_path(date: Date.current.iso8601)
  end

  test "navigating months shows the requested month" do
    sign_in_as users(:one)

    get diary_calendar_path(month: "2020-01")

    assert_response :success
    assert_select ".cal-nav__label", text: I18n.l(Date.new(2020, 1, 1), format: :calendar_month).capitalize
    assert_select ".cal__day--today", count: 0
  end

  test "the calendar only marks the signed-in user's days" do
    sign_in_as users(:one)

    get diary_calendar_path(month: "2020-01")

    assert_select ".cal__day--logged", count: 0
  end

  test "the calendar marks another user's own logged day" do
    sign_in_as users(:two)

    get diary_calendar_path(month: "2020-01")

    assert_select "a.cal__day--logged[href=?]", diary_path(date: "2020-01-15")
  end

  test "the calendar returns to the day view" do
    sign_in_as users(:one)

    get diary_calendar_path

    assert_select ".topbar__btn[href=?]", diary_path
  end

  test "the calendar requires authentication" do
    get diary_calendar_path

    assert_redirected_to new_registration_path
  end
end
