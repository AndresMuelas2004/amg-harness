require "test_helper"

class MealEntryTest < ActiveSupport::TestCase
  test "is valid with a title and eaten_at" do
    entry = users(:one).meal_entries.new(title: "Cena", eaten_at: Time.current)

    assert_predicate entry, :valid?
  end

  test "requires a title" do
    entry = users(:one).meal_entries.new(title: "", eaten_at: Time.current)

    assert_predicate entry, :invalid?
    assert_predicate entry.errors[:title], :any?
  end

  test "requires an eaten_at" do
    entry = users(:one).meal_entries.new(title: "Cena", eaten_at: nil)

    assert_predicate entry, :invalid?
    assert_predicate entry.errors[:eaten_at], :any?
  end

  test "is valid without a meal_type" do
    entry = users(:one).meal_entries.new(title: "Cena", eaten_at: Time.current, meal_type: nil)

    assert_predicate entry, :valid?
  end

  test "rejects an unknown meal_type" do
    entry = users(:one).meal_entries.new(title: "Cena", eaten_at: Time.current, meal_type: "brunch")

    assert_predicate entry, :invalid?
    assert_predicate entry.errors[:meal_type], :any?
  end

  test "for_day returns only that day's entries" do
    assert_equal 2, users(:one).meal_entries.for_day(Date.current).count
  end

  test "ordered sorts by meal_type rank" do
    titles = users(:one).meal_entries.for_day(Date.current).ordered.pluck(:title)

    assert_equal [ meal_entries(:today_breakfast).title, meal_entries(:today_lunch).title ], titles
  end

  test "default_eaten_at derives the hour from the meal_type" do
    entry = MealEntry.new(meal_type: "dinner")

    assert_equal 21, entry.default_eaten_at(Date.new(2026, 7, 6)).hour
  end

  test "days_with_entries lists the days that have an entry in the month" do
    days = users(:two).meal_entries.days_with_entries(Date.new(2020, 1, 1))

    assert_equal Set[Date.new(2020, 1, 15)], days
  end

  test "days_with_entries collapses several entries on one day into a single date" do
    days = users(:one).meal_entries.days_with_entries(Date.current)

    assert_equal Set[Date.current], days
  end

  test "days_with_entries is scoped to the receiver" do
    days = users(:one).meal_entries.days_with_entries(Date.new(2020, 1, 1))

    assert_empty days
  end
end
