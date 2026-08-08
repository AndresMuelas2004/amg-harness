require "test_helper"

module LLM
  module Tools
    class ListDayTest < ActiveSupport::TestCase
      # A day with no fixtures, so assertions see only what each test creates.
      DAY = Date.new(2030, 1, 1)

      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "lists only the current user's meals for the day" do
        users(:one).meal_entries.create!(title: "Mi comida", meal_type: "lunch", eaten_at: at)
        users(:two).meal_entries.create!(title: "Ajena", eaten_at: at)

        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/Mi comida/, result)
        assert_no_match(/Ajena/, result)
      end

      test "opens with a scope header counting meals and foods" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Pollo")
        entry.meal_items.create!(name: "Arroz")

        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/## Diary for 2030-01-01 — 1 meal, 2 foods/, result)
      end

      test "reports an empty day with its scope" do
        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/## Diary for 2030-01-01 — empty/, result)
        assert_match(/No meals have been logged/i, result)
      end

      test "flags items without nutritional values" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Pan")

        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/Pan — no nutritional values/i, result)
      end

      test "renders a quantity only when one was recorded" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        entry.meal_items.create!(name: "Arroz", quantity: 150, unit: "g", calories: 130)
        entry.meal_items.create!(name: "Plátano", unit: "unit", calories: 105)

        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/Arroz — 150 g · 130 kcal/, result)
        assert_match(/Plátano — 105 kcal/, result)
        assert_no_match(/0 unit/, result)
      end

      test "exposes entry and item ids" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        item = entry.meal_items.create!(name: "Pollo")

        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/\[entry_id: #{entry.id}\]/, result)
        assert_match(/\[item_id: #{item.id}\]/, result)
      end

      test "names an item-less entry as a food without values and counts it" do
        users(:one).meal_entries.create!(title: "Yogur", eaten_at: at)

        result = LLM::Tools::ListDay.new.execute(date: DAY.iso8601)

        assert_match(/1 meal, 1 food/, result)
        assert_match(/Yogur \[entry_id: \d+\] — no items, no nutritional values/, result)
      end

      test "rejects a malformed date instead of silently reading today" do
        result = LLM::Tools::ListDay.new.execute(date: "not-a-date")

        assert_match(/\AError: invalid date/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
