require "test_helper"

class FoodsControllerTest < ActionDispatch::IntegrationTest
  test "lists only the signed-in user's foods" do
    sign_in_as users(:one)

    get foods_path

    assert_response :success
    assert_select ".food", count: users(:one).foods.count
    assert_select "h3", text: foods(:salmon).name
    assert_select "h3", text: foods(:others_yogurt).name, count: 0
  end

  test "the catalog cards show only the name — no reference tag or values" do
    sign_in_as users(:one)

    get foods_path

    assert_response :success
    # Reference and values only live inside a food (its form), never on the card.
    assert_select ".tag--ref", count: 0
    assert_select ".values", count: 0
    assert_select "h3", text: foods(:salmon).name
    assert_select "h3", text: foods(:oats).name
  end

  test "offers a new-food action in the top bar" do
    sign_in_as users(:one)

    get foods_path

    assert_select ".topbar__actions a[href=?]", new_food_path
  end

  test "the new-food screen has a back action to the catalog" do
    sign_in_as users(:one)

    get new_food_path

    assert_response :success
    assert_select "header.topbar a[href=?]", foods_path
  end

  test "creates a food with a photo and signs it to the current user" do
    sign_in_as users(:one)

    assert_difference -> { users(:one).foods.count }, 1 do
      post foods_path, params: { food: {
        name: "Yogur griego", serving_kind: "unit",
        photos: [ fixture_file_upload("food.png", "image/png") ]
      } }
    end

    assert_redirected_to foods_path
    follow_redirect!
    assert_select ".toast--notice .toast__message", text: I18n.t("foods.create.saved")
    assert_predicate users(:one).foods.order(:created_at).last.photos, :attached?
  end

  test "creates a food with brand, description and the extended nutrients" do
    sign_in_as users(:one)

    post foods_path, params: { food: {
      name: "Yogur griego", brand: "Hacendado",
      description: "Griego natural sin azúcar", serving_kind: "unit",
      calories: 97, fat_g: 5, saturated_fat_g: 3.2,
      carbs_g: 4, sugars_g: 4, fiber_g: 0, protein_g: 9, salt_g: 0.1
    } }

    assert_redirected_to foods_path
    food = users(:one).foods.order(:created_at).last
    assert_equal "Hacendado", food.brand
    assert_equal "Griego natural sin azúcar", food.description
    assert_equal 3.2, food.saturated_fat_g.to_f
    assert_equal 4, food.sugars_g.to_f
    assert_equal 0, food.fiber_g.to_f
    assert_equal 0.1, food.salt_g.to_f
  end

  test "creates a food with two photos and the card shows the first" do
    sign_in_as users(:one)

    post foods_path, params: { food: {
      name: "Yogur griego", photos: [
        fixture_file_upload("food.png", "image/png"),
        fixture_file_upload("label.png", "image/png")
      ]
    } }

    food = users(:one).foods.order(:created_at).last
    assert_equal 2, food.photos.count

    get foods_path
    assert_select ".food__thumb img[alt=?]", food.name
  end

  test "reading the photos skips form validation, since the photos supply the name" do
    sign_in_as users(:one)

    get new_food_path

    # Without formnovalidate the browser would demand the required name before
    # submitting the photos — and the name is one of the things being read.
    assert_response :success
    assert_select "button[formaction=?][formnovalidate]", food_extraction_path
  end

  test "the photo hint no longer promises automatic extraction" do
    sign_in_as users(:one)

    get new_food_path

    assert_response :success
    assert_select ".photo-field__drop span", text: I18n.t("foods.form.photo_hint")
  end

  test "rejects a food without a name and creates nothing" do
    sign_in_as users(:one)

    assert_no_difference -> { Food.count } do
      post foods_path, params: { food: { name: "" } }
    end

    assert_response :unprocessable_entity
    assert_select ".banner--error", text: I18n.t("foods.form.error_banner")
  end

  test "updates a food" do
    sign_in_as users(:one)

    patch food_path(foods(:oats)), params: { food: { name: "Copos de avena" } }

    assert_redirected_to foods_path
    assert_equal "Copos de avena", foods(:oats).reload.name
  end

  test "deletes a food" do
    sign_in_as users(:one)

    assert_difference -> { users(:one).foods.count }, -1 do
      delete food_path(foods(:salmon))
    end

    assert_redirected_to foods_path
  end

  test "cannot reach another user's food" do
    sign_in_as users(:one)

    get edit_food_path(foods(:others_yogurt))

    assert_response :not_found
  end

  test "requires authentication" do
    get foods_path

    assert_redirected_to new_registration_path
  end
end
