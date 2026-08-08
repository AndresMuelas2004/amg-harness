require "test_helper"

class TrainingBlockTest < ActiveSupport::TestCase
  test "requires a name" do
    block = training_profiles(:two_training).training_blocks.build(name: "")

    assert_predicate block, :invalid?
    assert_predicate block.errors[:name], :any?
  end

  test "is valid with only a name" do
    block = training_profiles(:two_training).training_blocks.build(name: "Gimnasio")

    assert_predicate block, :valid?
  end

  test "normalizes the name by trimming it" do
    block = training_profiles(:two_training).training_blocks.build(name: "  Gimnasio  ")

    block.validate

    assert_equal "Gimnasio", block.name
  end

  test "accepts days within the known set" do
    block = training_profiles(:two_training).training_blocks.build(name: "Gimnasio", days: %w[mon wed fri])

    assert_predicate block, :valid?
  end

  test "rejects a day outside the known set" do
    block = training_profiles(:two_training).training_blocks.build(name: "Gimnasio", days: %w[mon funday])

    assert_predicate block, :invalid?
    assert_predicate block.errors[:days], :any?
  end

  test "normalizes days by dropping blanks and duplicates" do
    block = training_profiles(:two_training).training_blocks.build(days: [ "mon", "mon", "", "wed" ])

    assert_equal %w[mon wed], block.days
  end
end
