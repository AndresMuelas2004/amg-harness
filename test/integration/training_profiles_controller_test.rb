require "test_helper"

class TrainingProfilesControllerTest < ActionDispatch::IntegrationTest
  test "edit renders for a user without a saved profile" do
    sign_in_as users(:one)

    get edit_training_profile_path

    assert_response :success
    assert_select "form#training_profile_form"
  end

  test "edit does not persist the lazily built profile" do
    sign_in_as users(:one)

    assert_no_difference -> { TrainingProfile.count } do
      get edit_training_profile_path
    end
  end

  test "edit lists the saved blocks" do
    sign_in_as users(:one)
    users(:one).create_training_profile!.training_blocks.create!(name: "Gimnasio")

    get edit_training_profile_path

    assert_select "#training_blocks .block-card--saved .block-card__name", text: "Gimnasio"
  end

  test "update creates the profile and persists the notes" do
    sign_in_as users(:one)

    assert_difference -> { TrainingProfile.count }, 1 do
      patch training_profile_path, params: { training_profile: {
        notes: "Dos días de gimnasio y tres de correr"
      } }
    end

    assert_redirected_to edit_training_profile_path
    follow_redirect!
    assert_select ".toast--notice .toast__message", text: I18n.t("training_profiles.update.saved")

    assert_equal "Dos días de gimnasio y tres de correr", users(:one).reload.training_profile.notes
  end

  test "auto-saves the notes over turbo without navigating" do
    sign_in_as users(:one)

    patch training_profile_path, params: { training_profile: { notes: "Auto" } }, as: :turbo_stream

    assert_response :no_content
    assert_equal "Auto", users(:one).reload.training_profile.notes
  end

  test "update leaves the saved blocks alone" do
    sign_in_as users(:one)
    users(:one).create_training_profile!.training_blocks.create!(name: "Gimnasio")

    assert_no_difference -> { TrainingBlock.count } do
      patch training_profile_path, params: { training_profile: { notes: "Solo notas" } }
    end

    assert_equal "Gimnasio", users(:one).reload.training_blocks.sole.name
  end

  test "does not touch another user's profile" do
    sign_in_as users(:one)

    patch training_profile_path, params: { training_profile: { notes: "Lo mío" } }

    assert_equal "Perfil ajeno", training_profiles(:two_training).reload.notes
  end

  test "requires authentication" do
    get edit_training_profile_path

    assert_redirected_to new_registration_path
  end
end
