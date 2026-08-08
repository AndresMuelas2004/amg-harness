require "test_helper"

module LLM
  module Tools
    class AddItemTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "links a catalog food case-insensitively and snapshots its values" do
        users(:one).foods.create!(name: "Plátano", serving_kind: "unit", calories: 105, protein_g: 1.3)
        entry = users(:one).meal_entries.create!(title: "Desayuno", eaten_at: at)

        result = LLM::Tools::AddItem.new.execute(entry_id: entry.id, name: "plátano")

        item = entry.meal_items.last
        assert_equal 105, item.calories.to_i
        assert_match(/\AADDED — /, result)
        assert_match(/Values snapshotted from catalog food "Plátano"/, result)
      end

      test "logs a free-text item without values and says so" do
        entry = users(:one).meal_entries.create!(title: "Desayuno", eaten_at: at)

        result = LLM::Tools::AddItem.new.execute(entry_id: entry.id, name: "Café")

        assert_nil entry.meal_items.last.calories
        assert_match(/No catalog food named "Café" — logged without values/, result)
      end

      test "linking a value-less food is named honestly" do
        users(:one).foods.create!(name: "Pan integral")
        entry = users(:one).meal_entries.create!(title: "Comida", eaten_at: at)

        result = LLM::Tools::AddItem.new.execute(entry_id: entry.id, name: "Pan integral", quantity: 30, unit: "g")

        item = entry.meal_items.last
        assert_equal 30, item.quantity.to_i
        assert_match(/30 g · no nutritional values/, result)
        assert_match(/which has no nutritional values either/, result)
      end

      test "cannot add to another user's entry" do
        foreign = users(:two).meal_entries.create!(title: "Ajena", eaten_at: at)

        result = LLM::Tools::AddItem.new.execute(entry_id: foreign.id, name: "Uva")

        assert_equal 0, foreign.meal_items.count
        assert_match(/\AError: no diary entry/, result)
      end

      private

      def at
        Time.zone.local(2030, 1, 1, 12)
      end
    end
  end
end
