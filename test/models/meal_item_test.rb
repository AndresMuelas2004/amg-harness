require "test_helper"

class MealItemTest < ActiveSupport::TestCase
  test "requires a name" do
    item = meal_entries(:today_lunch).meal_items.new(name: "")

    assert_predicate item, :invalid?
    assert_predicate item.errors[:name], :any?
  end

  test "snapshots name, values and unit from a linked food" do
    item = meal_entries(:today_lunch).meal_items.create!(food: foods(:salmon))

    assert_equal foods(:salmon).name, item.name
    assert_equal foods(:salmon).calories, item.calories
    assert_equal "g", item.unit
  end

  test "a free-text item keeps just its name" do
    item = meal_entries(:today_lunch).meal_items.create!(name: "Cebolla")

    assert_nil item.food_id
    assert_nil item.calories
  end

  test "accepts an inline reference's text span" do
    item = meal_entries(:today_lunch).meal_items.create!(
      food: foods(:salmon), text_start: 0, text_length: 6)

    assert_equal 0, item.text_start
    assert_equal 6, item.text_length
    assert_equal foods(:salmon).name, item.name
  end

  test "cannot link a food owned by another user" do
    item = meal_entries(:today_lunch).meal_items.new(food: foods(:others_yogurt))

    assert_predicate item, :invalid?
    assert_predicate item.errors[:food], :any?
  end

  test "deleting the food nullifies the link but keeps the snapshot" do
    item = meal_entries(:today_lunch).meal_items.create!(food: foods(:salmon))

    foods(:salmon).destroy
    item.reload

    assert_nil item.food_id
    assert_equal "Salmón fresco", item.name
    assert_not_nil item.calories
  end
end
