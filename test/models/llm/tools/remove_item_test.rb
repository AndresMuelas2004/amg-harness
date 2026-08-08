require "test_helper"

module LLM
  module Tools
    class RemoveItemTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "removes the item, keeps the entry, and counts what remains" do
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)
        item = entry.meal_items.create!(name: "Arroz")
        entry.meal_items.create!(name: "Pollo")

        result = LLM::Tools::RemoveItem.new.execute(item_id: item.id)

        assert entry.reload.persisted?
        assert_equal [ "Pollo" ], entry.meal_items.pluck(:name)
        assert_match(/\AREMOVED — "Arroz" from "Comida"/, result)
        assert_match(/keeps 1 item/, result)
      end

      test "says when the entry is left empty" do
        entry = users(:one).meal_entries.create!(title: "Desayuno", eaten_at: at)
        item = entry.meal_items.create!(name: "Plátano")

        result = LLM::Tools::RemoveItem.new.execute(item_id: item.id)

        assert_match(/now empty — no items, no nutritional values/, result)
      end

      test "cannot remove another user's item" do
        foreign = users(:two).meal_entries.create!(title: "Ajena", eaten_at: at)
        item = foreign.meal_items.create!(name: "Uva")

        result = LLM::Tools::RemoveItem.new.execute(item_id: item.id)

        assert_equal 1, foreign.meal_items.count
        assert_match(/\AError: no diary item/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
