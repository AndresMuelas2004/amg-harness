require "test_helper"

module LLM
  module Tools
    class ReadTheoryTest < ActiveSupport::TestCase
      setup { Current.user = users(:one) }
      teardown { Current.reset }

      test "defaults to the user's goal in their language" do
        users(:one).update!(goal: "cut", language: "es")

        result = LLM::Tools::ReadTheory.new.execute

        assert_match(/\A## FitMeal theory — cut \(es\)/, result)
        assert_match(/déficit calórico/i, result)
      end

      test "reads an explicit approach" do
        result = LLM::Tools::ReadTheory.new.execute(approach: "bulk")

        assert_match(/\A## FitMeal theory — bulk/, result)
      end

      test "rejects an unknown approach" do
        result = LLM::Tools::ReadTheory.new.execute(approach: "keto")

        assert_match(/\AError: unknown approach "keto"/, result)
      end

      test "asks for an approach when the user has no goal" do
        users(:one).update!(goal: nil)

        result = LLM::Tools::ReadTheory.new.execute

        assert_match(/\AError: no approach given/, result)
      end
    end
  end
end
