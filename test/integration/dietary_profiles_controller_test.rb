require "test_helper"

class DietaryProfilesControllerTest < ActionDispatch::IntegrationTest
  test "edit renders for a user without a saved profile" do
    sign_in_as users(:one)

    get edit_dietary_profile_path

    assert_response :success
    assert_select "form#dietary_profile_form"
  end

  test "edit does not persist the lazily built profile" do
    sign_in_as users(:one)

    assert_no_difference -> { DietaryProfile.count } do
      get edit_dietary_profile_path
    end
  end

  test "edit shows the common allergens as chips up front" do
    sign_in_as users(:one)

    get edit_dietary_profile_path

    assert_select ".field > .chips > .chip-toggle", count: DietaryProfile::DEFAULT_ALLERGENS.size
  end

  test "edit tucks the rarer allergens behind a closed disclosure" do
    sign_in_as users(:one)

    get edit_dietary_profile_path

    assert_select "details.disclosure:not([open]) .chip-toggle",
      count: DietaryProfile::MORE_ALLERGENS.size
  end

  test "edit opens the disclosure when a rarer allergen is already selected" do
    users(:one).create_dietary_profile!(allergens: %w[sesame])
    sign_in_as users(:one)

    get edit_dietary_profile_path

    assert_select "details.disclosure[open]"
  end

  test "update saves an allergen from behind the disclosure" do
    sign_in_as users(:one)

    patch dietary_profile_path, params: { dietary_profile: { allergens: [ "", "sesame" ] } }

    assert_equal %w[sesame], users(:one).reload.dietary_profile.allergens
  end

  test "update creates and persists the profile when none existed" do
    sign_in_as users(:one)

    assert_difference -> { DietaryProfile.count }, 1 do
      patch dietary_profile_path, params: { dietary_profile: {
        taste_notes: "Me gusta el pescado, odio el cilantro",
        allergens: [ "", "gluten", "milk" ],
        allergens_other: "Kiwi",
        health_notes: "Colesterol alto"
      } }
    end

    assert_redirected_to foods_path
    follow_redirect!
    assert_select ".toast--notice .toast__message", text: I18n.t("dietary_profiles.update.saved")

    profile = users(:one).reload.dietary_profile
    assert_equal "Me gusta el pescado, odio el cilantro", profile.taste_notes
    assert_equal %w[gluten milk], profile.allergens
    assert_equal "Kiwi", profile.allergens_other
    assert_equal "Colesterol alto", profile.health_notes
  end

  test "does not touch another user's profile" do
    sign_in_as users(:one)

    patch dietary_profile_path, params: { dietary_profile: { taste_notes: "Lo mío" } }

    assert_equal "Perfil ajeno", dietary_profiles(:two_profile).reload.taste_notes
  end

  test "requires authentication" do
    get edit_dietary_profile_path

    assert_redirected_to new_registration_path
  end
end
