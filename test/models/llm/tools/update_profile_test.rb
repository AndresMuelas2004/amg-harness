require "test_helper"

module LLM
  module Tools
    class UpdateProfileTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "updates weight and echoes before and after" do
        users(:one).update!(weight_kg: 74)

        result = LLM::Tools::UpdateProfile.new.execute(weight_kg: 72.5)

        assert_equal 72.5, users(:one).reload.weight_kg.to_f
        assert_match(/\AUPDATED — profile: weight_kg 72.5 \(was 74\)/, result)
      end

      test "updates the goal" do
        users(:one).update!(goal: "cut")

        result = LLM::Tools::UpdateProfile.new.execute(goal: "bulk")

        assert_equal "bulk", users(:one).reload.goal
        assert_match(/goal bulk \(was cut\)/, result)
      end

      test "requires at least one field" do
        result = LLM::Tools::UpdateProfile.new.execute

        assert_match(/\AError: nothing to change/, result)
      end

      test "rejects a malformed birth date" do
        result = LLM::Tools::UpdateProfile.new.execute(date_of_birth: "12/05/1996")

        assert_match(/\AError: invalid date/, result)
      end
    end
  end
end
