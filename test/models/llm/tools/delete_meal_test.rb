require "test_helper"

module LLM
  module Tools
    class DeleteMealTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "deletes the entry and names the items that went with it" do
        entry = users(:one).meal_entries.create!(title: "Desayuno", meal_type: "breakfast", eaten_at: at)
        entry.meal_items.create!(name: "Plátano")
        entry.meal_items.create!(name: "Pan")

        result = nil
        assert_difference -> { users(:one).meal_entries.count }, -1 do
          result = LLM::Tools::DeleteMeal.new.execute(entry_id: entry.id)
        end

        assert_match(/\ADELETED — "Desayuno" \(breakfast\)/, result)
        assert_match(/2 item\(s\) went with it: Plátano, Pan/, result)
      end

      test "deletes an item-less entry with a plain echo" do
        entry = users(:one).meal_entries.create!(title: "Cena", eaten_at: at)

        result = LLM::Tools::DeleteMeal.new.execute(entry_id: entry.id)

        assert_match(/\ADELETED — "Cena"/, result)
        assert_no_match(/went with it/, result)
      end

      test "cannot delete another user's entry" do
        foreign = users(:two).meal_entries.create!(title: "Ajena", eaten_at: at)

        result = nil
        assert_no_difference -> { users(:two).meal_entries.count } do
          result = LLM::Tools::DeleteMeal.new.execute(entry_id: foreign.id)
        end

        assert_match(/\AError: no diary entry/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
