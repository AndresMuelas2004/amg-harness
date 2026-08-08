require "test_helper"

class MealEntriesControllerTest < ActionDispatch::IntegrationTest
  # --- Quick-add (create from the diary) ---

  test "creates a simple entry with just a title on the given day" do
    sign_in_as users(:one)

    assert_difference -> { users(:one).meal_entries.count }, 1 do
      post meal_entries_path, params: { date: "2026-07-04", meal_entry: { title: "Merienda" } }
    end

    entry = users(:one).meal_entries.order(:created_at).last
    assert_equal Date.new(2026, 7, 4), entry.eaten_at.to_date
    assert_redirected_to diary_path(date: Date.new(2026, 7, 4))
  end

  test "derives the time from the meal type" do
    sign_in_as users(:one)

    post meal_entries_path, params: { date: "2026-07-04", meal_entry: { title: "Cena", meal_type: "dinner" } }

    assert_equal 21, users(:one).meal_entries.order(:created_at).last.eaten_at.hour
  end

  test "a blank title creates nothing and returns to the day" do
    sign_in_as users(:one)

    assert_no_difference -> { MealEntry.count } do
      post meal_entries_path, params: { date: "2026-07-04", meal_entry: { title: "" } }
    end

    assert_redirected_to diary_path(date: Date.new(2026, 7, 4))
  end

  test "quick-add creates an entry with an inline reference over a linked word" do
    sign_in_as users(:one)

    assert_difference -> { users(:one).meal_entries.count }, 1 do
      post meal_entries_path, params: { date: "2026-07-04", meal_entry: {
        title: "Comí Salmón fresco", meal_items_attributes: { "0" => {
          food_id: foods(:salmon).id, name: foods(:salmon).name,
          text_start: 5, text_length: foods(:salmon).name.length } } } }
    end

    item = users(:one).meal_entries.order(:created_at).last.meal_items.sole
    assert_equal foods(:salmon).id, item.food_id
    assert_equal 5, item.text_start
  end

  # --- Entry surface (show = edit) ---

  test "shows the entry surface for editing" do
    sign_in_as users(:one)

    get meal_entry_path(meal_entries(:today_lunch))

    assert_response :success
    assert_select "form#meal_entry_form textarea.canvas__input[name=?]", "meal_entry[title]"
    assert_includes @response.body, meal_entries(:today_lunch).title
  end

  test "renders a linked meal item as an inline reference" do
    sign_in_as users(:one)

    get meal_entry_path(meal_entries(:today_lunch))

    # today_lunch links salmon over "Salmón" (a positioned reference) plus a
    # free-text item; only the positioned reference surfaces on the editor.
    assert_select ".ref-tag", count: 1
    assert_select ".ref-tag input[name$=?][value=?]", "[food_id]", foods(:salmon).id.to_s
  end

  test "updates an entry's title" do
    sign_in_as users(:one)

    patch meal_entry_path(meal_entries(:today_lunch)), params: { meal_entry: { title: "Salmón al horno" } }

    assert_redirected_to diary_path(date: meal_entries(:today_lunch).eaten_at.to_date)
    assert_equal "Salmón al horno", meal_entries(:today_lunch).reload.title
  end

  # --- Foods on the entry (nested attributes) ---

  test "adds a free-text food to a meal" do
    sign_in_as users(:one)

    assert_difference -> { meal_entries(:today_lunch).meal_items.count }, 1 do
      patch meal_entry_path(meal_entries(:today_lunch)),
        params: { meal_entry: { meal_items_attributes: { "0" => { name: "Manzana" } } } }
    end

    item = meal_entries(:today_lunch).meal_items.order(:created_at).last
    assert_equal "Manzana", item.name
    assert_nil item.food_id
  end

  test "adds a catalog food and snapshots it" do
    sign_in_as users(:one)

    patch meal_entry_path(meal_entries(:today_lunch)),
      params: { meal_entry: { meal_items_attributes: { "0" => { food_id: foods(:salmon).id, name: "Salmón fresco" } } } }

    item = meal_entries(:today_lunch).meal_items.order(:created_at).last
    assert_equal foods(:salmon).id, item.food_id
    assert_equal foods(:salmon).calories, item.calories
  end

  test "adds an inline reference whose span covers the catalog food name" do
    sign_in_as users(:one)

    # Picking a suggestion swaps the typed word for the catalog food's full name,
    # so the span covers that name ("Salmón fresco") in the sentence.
    patch meal_entry_path(meal_entries(:today_lunch)),
      params: { meal_entry: { title: "Comí Salmón fresco al horno", meal_items_attributes: { "0" => {
        food_id: foods(:salmon).id, name: foods(:salmon).name,
        text_start: 5, text_length: foods(:salmon).name.length } } } }

    item = meal_entries(:today_lunch).meal_items.order(:created_at).last
    assert_equal foods(:salmon).id, item.food_id
    assert_equal foods(:salmon).name, item.name
    assert_equal foods(:salmon).name, meal_entries(:today_lunch).reload.title[item.text_start, item.text_length]
  end

  test "updates an inline reference's text span" do
    sign_in_as users(:one)

    # The editor resubmits each reference whole, so a move carries food_id + name.
    patch meal_entry_path(meal_entries(:today_lunch)),
      params: { meal_entry: { meal_items_attributes: { "0" => {
        id: meal_items(:lunch_salmon).id, food_id: foods(:salmon).id,
        name: "Salmón fresco", text_start: 4, text_length: 6 } } } }

    ref = meal_items(:lunch_salmon).reload
    assert_equal 4, ref.text_start
    assert_equal 6, ref.text_length
  end

  test "ignores a blank food row" do
    sign_in_as users(:one)

    assert_no_difference -> { MealItem.count } do
      patch meal_entry_path(meal_entries(:today_lunch)),
        params: { meal_entry: { meal_items_attributes: { "0" => { name: "" } } } }
    end
  end

  test "removes a food from a meal" do
    sign_in_as users(:one)

    assert_difference -> { meal_entries(:today_lunch).meal_items.count }, -1 do
      patch meal_entry_path(meal_entries(:today_lunch)),
        params: { meal_entry: { meal_items_attributes: { "0" => { id: meal_items(:lunch_free).id, _destroy: "1" } } } }
    end
  end

  test "rejects linking another user's food" do
    sign_in_as users(:one)

    assert_no_difference -> { MealItem.count } do
      patch meal_entry_path(meal_entries(:today_lunch)),
        params: { meal_entry: { meal_items_attributes: { "0" => { food_id: foods(:others_yogurt).id, name: "X" } } } }
    end

    assert_response :unprocessable_entity
  end

  # --- Delete / access ---

  test "deletes an entry" do
    sign_in_as users(:one)

    assert_difference -> { users(:one).meal_entries.count }, -1 do
      delete meal_entry_path(meal_entries(:today_lunch))
    end

    assert_redirected_to diary_path(date: meal_entries(:today_lunch).eaten_at.to_date)
  end

  test "cannot reach another user's entry" do
    sign_in_as users(:one)

    get meal_entry_path(meal_entries(:others_today))

    assert_response :not_found
  end

  test "requires authentication" do
    get meal_entry_path(meal_entries(:today_lunch))

    assert_redirected_to new_registration_path
  end
end
