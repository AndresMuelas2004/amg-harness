require "test_helper"

class DietaryProfileTest < ActiveSupport::TestCase
  test "is valid with no fields filled in" do
    profile = users(:one).build_dietary_profile

    assert_predicate profile, :valid?
  end

  test "accepts allergens within the known set" do
    profile = users(:one).build_dietary_profile(allergens: %w[gluten milk eggs])

    assert_predicate profile, :valid?
  end

  test "rejects an allergen outside the known set" do
    profile = users(:one).build_dietary_profile(allergens: %w[gluten chocolate])

    assert_predicate profile, :invalid?
    assert_predicate profile.errors[:allergens], :any?
  end

  test "normalizes allergens by dropping blanks and duplicates" do
    profile = users(:one).build_dietary_profile(allergens: [ "gluten", "gluten", "", "milk" ])

    assert_equal %w[gluten milk], profile.allergens
  end

  test "the shown and hidden allergens split the known set without overlap" do
    assert_equal DietaryProfile::ALLERGENS.sort,
      (DietaryProfile::DEFAULT_ALLERGENS + DietaryProfile::MORE_ALLERGENS).sort
  end

  test "destroying the user destroys its dietary profile" do
    assert_difference -> { DietaryProfile.count }, -1 do
      users(:two).destroy
    end
  end
end
