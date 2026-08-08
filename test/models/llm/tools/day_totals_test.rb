require "test_helper"

module LLM
  module Tools
    class DayTotalsTest < ActiveSupport::TestCase
      # A day with no fixtures, so totals reflect only what each test creates.
      DAY = Date.new(2030, 1, 1)

      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "sums calories and macros from valued items" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Pollo", calories: 200, protein_g: 30, carbs_g: 0, fat_g: 8)
        entry.meal_items.create!(name: "Arroz", calories: 150, protein_g: 3, carbs_g: 33, fat_g: 1)

        result = LLM::Tools::DayTotals.new.execute(date: DAY.iso8601)

        assert_match(/350 kcal/, result)
        assert_match(/Coverage: all 2 foods counted/i, result)
      end

      test "reports partial coverage naming the food that lacks values" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Pollo", calories: 200)
        entry.meal_items.create!(name: "Ensalada")

        result = LLM::Tools::DayTotals.new.execute(date: DAY.iso8601)

        assert_match(/Coverage: 1 of 2 foods counted/i, result)
        assert_match(/Missing values: Ensalada/, result)
      end

      test "counts an item-less entry as a food without values" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Pollo", calories: 200)
        users(:one).meal_entries.create!(title: "Yogur", eaten_at: at)

        result = LLM::Tools::DayTotals.new.execute(date: DAY.iso8601)

        assert_match(/Coverage: 1 of 2 foods counted/i, result)
        assert_match(/Missing values: Yogur/, result)
      end

      test "computes nothing when no food has values, naming them all" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Fruta")

        result = LLM::Tools::DayTotals.new.execute(date: DAY.iso8601)

        assert_match(/none carry nutritional values/i, result)
        assert_match(/Missing values: Fruta/, result)
      end

      test "reports an empty day" do
        result = LLM::Tools::DayTotals.new.execute(date: DAY.iso8601)

        assert_match(/No meals logged/i, result)
      end

      test "rejects a malformed date instead of silently reading today" do
        result = LLM::Tools::DayTotals.new.execute(date: "13/01/2030")

        assert_match(/\AError: invalid date/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
