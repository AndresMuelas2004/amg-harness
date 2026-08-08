require "test_helper"

module LLM
  module Tools
    class EditItemTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "sets values on a logged item that lacked them" do
        entry = users(:one).meal_entries.create!(title: "Desayuno", eaten_at: at)
        item = entry.meal_items.create!(name: "Pan integral")

        result = LLM::Tools::EditItem.new.execute(item_id: item.id, quantity: 40, unit: "g", calories: 100)

        item.reload
        assert_equal 100, item.calories.to_i
        assert_equal 40, item.quantity.to_i
        assert_match(/\AUPDATED — Pan integral — 40 g · 100 kcal/, result)
      end

      test "changes only the provided fields" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        item = entry.meal_items.create!(name: "Arroz", quantity: 150, unit: "g", calories: 130)

        LLM::Tools::EditItem.new.execute(item_id: item.id, quantity: 200)

        item.reload
        assert_equal 200, item.quantity.to_i
        assert_equal 130, item.calories.to_i
      end

      test "requires at least one field" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        item = entry.meal_items.create!(name: "Arroz")

        result = LLM::Tools::EditItem.new.execute(item_id: item.id)

        assert_match(/\AError: nothing to change/, result)
      end

      test "cannot edit another user's item" do
        foreign = users(:two).meal_entries.create!(title: "Ajena", eaten_at: at)
        item = foreign.meal_items.create!(name: "Uva")

        result = LLM::Tools::EditItem.new.execute(item_id: item.id, calories: 50)

        assert_nil item.reload.calories
        assert_match(/\AError: no diary item/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
