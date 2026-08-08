require "test_helper"

module LLM
  module Tools
    class LogMealTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "logs a meal scoped to the current user and echoes it back" do
        result = nil
        assert_difference -> { users(:one).meal_entries.count }, 1 do
          result = LLM::Tools::LogMeal.new.execute(title: "Ensalada", meal_type: "lunch")
        end

        entry = users(:one).meal_entries.order(:created_at).last
        assert_equal "Ensalada", entry.title
        assert_equal "lunch", entry.meal_type
        assert_match(/\ALOGGED — "Ensalada" \(lunch\)/, result)
        assert_match(/\[entry_id: #{entry.id}\]/, result)
        assert_match(/no items and no nutritional values/, result)
      end

      test "logs with only a title, no meal type" do
        result = LLM::Tools::LogMeal.new.execute(title: "Snack rápido")

        assert_match(/\ALOGGED — "Snack rápido"/, result)
        assert_nil users(:one).meal_entries.order(:created_at).last.meal_type
      end

      test "returns an error and creates nothing for a blank title" do
        result = nil
        assert_no_difference -> { users(:one).meal_entries.count } do
          result = LLM::Tools::LogMeal.new.execute(title: "   ")
        end

        assert_match(/\AError: could not log the meal/, result)
      end

      test "logs on a given past day" do
        LLM::Tools::LogMeal.new.execute(title: "Cena", meal_type: "dinner", date: "2026-07-01")

        entry = users(:one).meal_entries.order(:created_at).last
        assert_equal Date.new(2026, 7, 1), entry.eaten_at.to_date
      end

      test "rejects a malformed date and writes nothing" do
        result = nil
        assert_no_difference -> { users(:one).meal_entries.count } do
          result = LLM::Tools::LogMeal.new.execute(title: "Cena", date: "mañana")
        end

        assert_match(/\AError: invalid date/, result)
      end
    end
  end
end
