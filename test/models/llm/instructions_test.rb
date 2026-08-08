require "test_helper"

module LLM
  class InstructionsTest < ActiveSupport::TestCase
    test "includes the persona and today's date" do
      out = LLM::Instructions.call(users(:one))

      assert_match "FitMeal Agent", out
      assert_includes out, Date.current.strftime("%A, %-d %B %Y")
    end

    test "directs the reply in the user's language (Spanish by default)" do
      out = LLM::Instructions.call(users(:one))

      assert_match(/reply in Spanish/i, out)
    end

    test "names English for an English user" do
      users(:one).update!(language: "en")
      out = LLM::Instructions.call(users(:one))

      assert_match(/reply in English/i, out)
    end

    test "includes the user's goal when set" do
      users(:one).update!(goal: "cut")
      out = LLM::Instructions.call(users(:one))

      assert_match(/cutting/i, out)
    end

    test "includes present profile data with units" do
      users(:one).update!(sex: "male", height_cm: 180, weight_kg: 75)
      out = LLM::Instructions.call(users(:one))

      assert_match(/height 180 cm/i, out)
      assert_match(/weight 75 kg/i, out)
    end

    test "a user with no profile data yields a valid prompt with no nils or empty lines" do
      out = LLM::Instructions.call(users(:one))

      assert_not_includes out, "nil"
      assert_no_match(/Profile:/, out)
      assert_no_match(/Their goal:/, out)
    end

    test "computes age from date of birth" do
      users(:one).update!(date_of_birth: (Date.current - 30.years))
      out = LLM::Instructions.call(users(:one))

      assert_match(/age 30/i, out)
    end
  end
end
