require "test_helper"

module LLM
  module Tools
    class ListFoodsTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "lists only the current user's foods with basis, values and ids" do
        food = users(:one).foods.create!(name: "Pollo", serving_kind: "weight", calories: 165, protein_g: 31)
        users(:two).foods.create!(name: "Ajeno", calories: 1)

        result = LLM::Tools::ListFoods.new.execute

        assert_match(/## Food catalog — /, result)
        assert_match(/Pollo — per 100 g: 165 kcal, P 31 g \[food_id: #{food.id}\]/, result)
        assert_no_match(/Ajeno/, result)
      end

      test "flags foods without values" do
        users(:one).foods.create!(name: "Pan integral")

        result = LLM::Tools::ListFoods.new.execute

        assert_match(/Pan integral — no nutritional values/, result)
      end

      test "a filter with no match states the scope and the catalog size" do
        result = LLM::Tools::ListFoods.new.execute(query: "wasabi")

        assert_match(/0 foods matching "wasabi"/, result)
        assert_match(/holds \d+ foods? in total/, result)
      end

      test "filters by partial case-insensitive name" do
        users(:one).foods.create!(name: "Pechuga de pollo", calories: 165)
        users(:one).foods.create!(name: "Arroz", calories: 130)

        result = LLM::Tools::ListFoods.new.execute(query: "POLLO")

        assert_match(/Pechuga de pollo/, result)
        assert_no_match(/Arroz/, result)
      end
    end
  end
end
