require "test_helper"

class Food::ExtractionSanityCheckTest < ActiveSupport::TestCase
  # One rule per test. Each case is a table a model could return confidently and
  # still have got wrong — that's the only thing these checks exist to catch.

  test "says nothing about a label whose numbers hold together" do
    assert_empty check(serving_kind: "weight", calories: 97.0, fat_g: 5.0,
                       saturated_fat_g: 3.4, carbs_g: 3.6, sugars_g: 3.6, protein_g: 9.0)
  end

  test "flags energy the macros cannot account for" do
    # 4·10 + 4·10 + 9·10 is 170 kcal, not 600: a decimal point went missing.
    assert_equal [ :numbers_dont_add_up ],
                 check(calories: 600.0, carbs_g: 10.0, protein_g: 10.0, fat_g: 10.0)
  end

  test "says nothing about energy when one of the macros is missing" do
    assert_empty check(calories: 600.0, carbs_g: 10.0, protein_g: 10.0)
  end

  test "flags printed calories when carbs, protein and fat are all zero" do
    # No zero-estimate guard: 500 kcal against a 0 kcal estimate is exactly the
    # mismatch this check exists to catch.
    assert_equal [ :numbers_dont_add_up ],
                 check(calories: 500.0, carbs_g: 0.0, protein_g: 0.0, fat_g: 0.0)
  end

  test "says nothing about a small estimate whose kcal gap sits under the floor" do
    # 4·2.5 is 10 kcal expected; 13 printed is a 30% relative miss but only a
    # 3 kcal gap, under the 20 kcal floor.
    assert_empty check(calories: 13.0, carbs_g: 2.5, protein_g: 0.0, fat_g: 0.0)
  end

  test "lets fibre account for energy that carbs, protein and fat alone would flag" do
    # 4·50 + 4·10 + 9·8 is 312 kcal against 380 printed (21.8% miss, would flag).
    # Folding in 2·20 for fibre brings the estimate to 352 kcal (8% miss).
    assert_empty check(calories: 380.0, carbs_g: 50.0, protein_g: 10.0, fat_g: 8.0, fiber_g: 20.0)
  end

  test "flags saturates above total fat" do
    assert_equal [ :saturated_over_fat ], check(fat_g: 2.0, saturated_fat_g: 5.0)
  end

  test "flags sugars above total carbohydrate" do
    assert_equal [ :sugars_over_carbs ], check(carbs_g: 4.0, sugars_g: 9.0)
  end

  test "flags macros that outweigh the 100 g holding them" do
    assert_equal [ :exceeds_100g ],
                 check(serving_kind: "weight", fat_g: 40.0, carbs_g: 40.0, protein_g: 40.0)
  end

  test "allows heavy macros when the values are per unit" do
    assert_empty check(serving_kind: "unit", fat_g: 40.0, carbs_g: 40.0, protein_g: 40.0)
  end

  private

  def check(**attributes)
    Food::ExtractionSanityCheck.call(attributes)
  end
end
