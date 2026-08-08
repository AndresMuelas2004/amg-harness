require "test_helper"

module LLM
  module Tools
    class EditMealTest < ActiveSupport::TestCase
      DAY = Date.new(2030, 1, 1)

      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "changes only the provided fields and echoes the new state" do
        entry = users(:one).meal_entries.create!(title: "Comida", meal_type: "lunch", eaten_at: at)

        result = LLM::Tools::EditMeal.new.execute(entry_id: entry.id, meal_type: "dinner")

        entry.reload
        assert_equal "dinner", entry.meal_type
        assert_equal "Comida", entry.title
        assert_match(/\AUPDATED — Comida \[meal_type: dinner\]/, result)
      end

      test "moves an entry to another day" do
        entry = users(:one).meal_entries.create!(title: "Cena", meal_type: "dinner", eaten_at: at)

        LLM::Tools::EditMeal.new.execute(entry_id: entry.id, date: "2030-01-02")

        assert_equal Date.new(2030, 1, 2), entry.reload.eaten_at.to_date
      end

      test "cannot edit another user's entry" do
        foreign = users(:two).meal_entries.create!(title: "Ajena", eaten_at: at)

        result = LLM::Tools::EditMeal.new.execute(entry_id: foreign.id, title: "Robada")

        assert_equal "Ajena", foreign.reload.title
        assert_match(/\AError: no diary entry/, result)
      end

      test "requires at least one field" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)

        result = LLM::Tools::EditMeal.new.execute(entry_id: entry.id)

        assert_match(/\AError: nothing to change/, result)
      end

      test "rejects a blank title instead of silently keeping the old one" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)

        result = LLM::Tools::EditMeal.new.execute(entry_id: entry.id, title: "   ")

        assert_equal "Comida", entry.reload.title
        assert_match(/\AError: could not update/, result)
      end

      test "rejects a malformed date without touching the entry" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)

        result = LLM::Tools::EditMeal.new.execute(entry_id: entry.id, date: "01/02/2030")

        assert_equal DAY, entry.reload.eaten_at.to_date
        assert_match(/\AError: invalid date/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
