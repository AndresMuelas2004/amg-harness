require "test_helper"

module LLM
  class ModelConfigTest < ActiveSupport::TestCase
    test "the default model is part of the rotation set" do
      assert_includes LLM::ModelConfig.rotation, LLM::ModelConfig.default_id
    end

    test "known? recognizes a rotation model" do
      assert LLM::ModelConfig.known?(LLM::ModelConfig.default_id)
    end

    test "known? rejects a model outside the rotation set" do
      assert_not LLM::ModelConfig.known?("openai/gpt-4o")
    end
  end
end
