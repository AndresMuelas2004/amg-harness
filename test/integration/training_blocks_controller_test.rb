require "test_helper"

class TrainingBlocksControllerTest < ActionDispatch::IntegrationTest
  test "new renders a blank draft form in the draft slot" do
    sign_in_as users(:one)

    get new_training_block_path

    assert_response :success
    assert_select "turbo-frame#new_training_block form"
  end

  test "create persists the block and lazily creates the profile" do
    sign_in_as users(:one)

    assert_difference [ "TrainingProfile.count", "TrainingBlock.count" ], 1 do
      post training_blocks_path, params: { training_block: {
        name: "Gimnasio", description: "Pesas",
        days: [ "", "mon", "wed" ], schedule: "19h", frequency: "3 veces/semana"
      } }
    end

    block = users(:one).reload.training_blocks.sole
    assert_equal "Gimnasio", block.name
    assert_equal "Pesas", block.description
    assert_equal %w[mon wed], block.days
    assert_equal "19h", block.schedule
    assert_equal "3 veces/semana", block.frequency
  end

  test "create streams the saved card into the list and empties the draft slot" do
    sign_in_as users(:one)

    post training_blocks_path, params: { training_block: { name: "Gimnasio" } },
         as: :turbo_stream

    assert_response :success
    assert_select "turbo-stream[action=append][target=training_blocks]"
    assert_select "turbo-stream[action=update][target=new_training_block]"
  end

  test "create rejects a block with no name" do
    sign_in_as users(:one)

    assert_no_difference -> { TrainingBlock.count } do
      post training_blocks_path, params: { training_block: { name: "", schedule: "19h" } }
    end

    assert_response :unprocessable_entity
    assert_select ".banner--error", text: I18n.t("training_blocks.form.error_banner")
  end

  test "create does not persist a profile when the block is invalid" do
    sign_in_as users(:one)

    assert_no_difference -> { TrainingProfile.count } do
      post training_blocks_path, params: { training_block: { name: "" } }
    end
  end

  test "edit renders the block's form inside its own frame" do
    sign_in_as users(:one)
    block = block_for(users(:one))

    get edit_training_block_path(block)

    assert_response :success
    assert_select "turbo-frame#training_block_#{block.id} form"
  end

  test "update saves the block's new values" do
    sign_in_as users(:one)
    block = block_for(users(:one))

    patch training_block_path(block), params: { training_block: {
      name: "Carrera", days: [ "", "sat" ], schedule: "08h"
    } }

    block.reload
    assert_equal "Carrera", block.name
    assert_equal %w[sat], block.days
    assert_equal "08h", block.schedule
  end

  test "update streams the refreshed card back into its frame" do
    sign_in_as users(:one)
    block = block_for(users(:one))

    patch training_block_path(block), params: { training_block: { name: "Carrera" } },
          as: :turbo_stream

    assert_response :success
    assert_select "turbo-stream[action=replace][target=training_block_#{block.id}]"
  end

  test "update rejects blanking the name" do
    sign_in_as users(:one)
    block = block_for(users(:one))

    patch training_block_path(block), params: { training_block: { name: "" } }

    assert_response :unprocessable_entity
    assert_equal "Gimnasio", block.reload.name
  end

  test "destroy removes the block" do
    sign_in_as users(:one)
    block = block_for(users(:one))

    assert_difference -> { TrainingBlock.count }, -1 do
      delete training_block_path(block)
    end

    assert_not TrainingBlock.exists?(block.id)
  end

  test "destroy streams the card out of the list" do
    sign_in_as users(:one)
    block = block_for(users(:one))

    delete training_block_path(block), as: :turbo_stream

    assert_response :success
    assert_select "turbo-stream[action=remove][target=training_block_#{block.id}]"
  end

  test "cannot edit another user's block" do
    sign_in_as users(:one)

    get edit_training_block_path(training_blocks(:two_gym))

    assert_response :not_found
  end

  test "cannot update another user's block" do
    sign_in_as users(:one)

    patch training_block_path(training_blocks(:two_gym)), params: { training_block: { name: "Mío" } }

    assert_response :not_found
    assert_equal "Gimnasio ajeno", training_blocks(:two_gym).reload.name
  end

  test "cannot destroy another user's block" do
    sign_in_as users(:one)

    assert_no_difference -> { TrainingBlock.count } do
      delete training_block_path(training_blocks(:two_gym))
    end

    assert_response :not_found
  end

  test "requires authentication" do
    get new_training_block_path

    assert_redirected_to new_registration_path
  end

  private
    def block_for(user)
      user.create_training_profile!.training_blocks.create!(name: "Gimnasio", days: %w[mon])
    end
end
