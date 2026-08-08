require "test_helper"

class FoodTest < ActiveSupport::TestCase
  test "is valid with just a name" do
    food = users(:one).foods.new(name: "Plátano")

    assert_predicate food, :valid?
  end

  test "requires a name" do
    food = users(:one).foods.new(name: "")

    assert_predicate food, :invalid?
    assert_predicate food.errors[:name], :any?
  end

  test "strips the name" do
    food = users(:one).foods.new(name: "  Avena  ")
    food.validate

    assert_equal "Avena", food.name
  end

  test "has no serving_kind by default" do
    assert_nil Food.new.serving_kind
  end

  test "is valid without a serving_kind" do
    assert_predicate users(:one).foods.new(name: "Plátano", serving_kind: nil), :valid?
  end

  test "rejects an unknown serving_kind" do
    food = users(:one).foods.new(name: "X", serving_kind: "spoonful")

    assert_predicate food, :invalid?
    assert_predicate food.errors[:serving_kind], :any?
  end

  test "rejects a negative value" do
    food = users(:one).foods.new(name: "X", calories: -1)

    assert_predicate food, :invalid?
    assert_predicate food.errors[:calories], :any?
  end

  test "accepts brand, description and the extended nutrients" do
    food = users(:one).foods.new(
      name: "Yogur griego", brand: "Hacendado", description: "Griego natural sin azúcar",
      saturated_fat_g: 3.2, sugars_g: 4, fiber_g: 0, salt_g: 0.1
    )

    assert_predicate food, :valid?
  end

  test "strips the brand" do
    food = users(:one).foods.new(name: "X", brand: "  Hacendado  ")
    food.validate

    assert_equal "Hacendado", food.brand
  end

  test "rejects a negative extended nutrient" do
    food = users(:one).foods.new(name: "X", sugars_g: -1)

    assert_predicate food, :invalid?
    assert_predicate food.errors[:sugars_g], :any?
  end

  test "values? is false when no value is present" do
    assert_not users(:one).foods.new(name: "X").values?
  end

  test "values? is true when any value is present" do
    assert_predicate users(:one).foods.new(name: "X", protein_g: 3), :values?
  end

  test "values? is true when only an extended nutrient is present" do
    assert_predicate users(:one).foods.new(name: "X", fiber_g: 2), :values?
  end
end
