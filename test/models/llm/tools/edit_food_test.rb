require "test_helper"

module LLM
  module Tools
    class EditFoodTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "completes values on a food and reports linked snapshots untouched" do
        food = users(:one).foods.create!(name: "Pan integral")
        entry = users(:one).meal_entries.create!(title: "Desayuno", eaten_at: Time.zone.local(2030, 1, 1, 8))
        item = entry.meal_items.create!(name: "Pan integral", food: food)

        result = LLM::Tools::EditFood.new.execute(food_id: food.id, serving_kind: "weight", calories: 250)

        assert_equal 250, food.reload.calories.to_i
        assert_nil item.reload.calories
        assert_match(/\AUPDATED — Pan integral — per 100 g: 250 kcal/, result)
        assert_match(/1 diary item\(s\) reference this food and keep their old snapshot/, result)
      end

      test "requires at least one field" do
        food = users(:one).foods.create!(name: "Arroz")

        result = LLM::Tools::EditFood.new.execute(food_id: food.id)

        assert_match(/\AError: nothing to change/, result)
      end

      test "cannot edit another user's food" do
        foreign = users(:two).foods.create!(name: "Ajeno")

        result = LLM::Tools::EditFood.new.execute(food_id: foreign.id, calories: 1)

        assert_nil foreign.reload.calories
        assert_match(/\AError: no catalog food/, result)
      end
    end
  end
end
