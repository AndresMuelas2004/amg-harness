require "test_helper"

class TrainingProfileTest < ActiveSupport::TestCase
  test "is valid with no fields filled in" do
    profile = users(:one).build_training_profile

    assert_predicate profile, :valid?
  end

  test "destroying the user destroys its training profile and blocks" do
    assert_difference "TrainingProfile.count" => -1, "TrainingBlock.count" => -1 do
      users(:two).destroy
    end
  end
end
