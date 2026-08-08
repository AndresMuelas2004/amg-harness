require "test_helper"

module LLM
  module Tools
    class AddFoodTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "creates a food with basis and values, scoped to the user" do
        result = nil
        assert_difference -> { users(:one).foods.count }, 1 do
          result = LLM::Tools::AddFood.new.execute(
            name: "Yogur griego", serving_kind: "weight",
            calories: 97, protein_g: 9, carbs_g: 3.9, fat_g: 5
          )
        end

        assert_match(/\ACREATED — Yogur griego — per 100 g: 97 kcal, P 9 g, C 3.9 g, F 5 g/, result)
      end

      test "creates a value-less food and names the absence" do
        result = LLM::Tools::AddFood.new.execute(name: "Té verde")

        assert_match(/\ACREATED — Té verde — no nutritional values/, result)
      end

      test "returns an error and creates nothing for a blank name" do
        result = nil
        assert_no_difference -> { users(:one).foods.count } do
          result = LLM::Tools::AddFood.new.execute(name: "  ")
        end

        assert_match(/\AError: could not create the food/, result)
      end
    end
  end
end
