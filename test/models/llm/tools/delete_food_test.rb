require "test_helper"

module LLM
  module Tools
    class DeleteFoodTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "deletes the food and reports the snapshot rule for linked items" do
        food = users(:one).foods.create!(name: "Plátano", calories: 105)
        entry = users(:one).meal_entries.create!(title: "Desayuno", eaten_at: Time.zone.local(2030, 1, 1, 8))
        item = entry.meal_items.create!(name: "Plátano", food: food)

        result = nil
        assert_difference -> { users(:one).foods.count }, -1 do
          result = LLM::Tools::DeleteFood.new.execute(food_id: food.id)
        end

        item.reload
        assert_nil item.food_id
        assert_equal 105, item.calories.to_i
        assert_match(/\ADELETED — food "Plátano"/, result)
        assert_match(/1 diary item\(s\) keep their snapshot/, result)
      end

      test "deleting an unreferenced food says so" do
        food = users(:one).foods.create!(name: "Aceite")

        result = LLM::Tools::DeleteFood.new.execute(food_id: food.id)

        assert_match(/No diary items referenced it/, result)
      end

      test "cannot delete another user's food" do
        foreign = users(:two).foods.create!(name: "Ajeno")

        result = nil
        assert_no_difference -> { users(:two).foods.count } do
          result = LLM::Tools::DeleteFood.new.execute(food_id: foreign.id)
        end

        assert_match(/\AError: no catalog food/, result)
      end
    end
  end
end
