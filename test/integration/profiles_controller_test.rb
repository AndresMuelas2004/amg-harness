require "test_helper"

class ProfilesControllerTest < ActionDispatch::IntegrationTest
  test "shows the profile when authenticated" do
    sign_in_as users(:one)

    get profile_path

    assert_response :success
  end

  test "no longer offers the language toggle (moved to settings)" do
    sign_in_as users(:one)

    get profile_path

    assert_select ".lang-toggle", false
  end

  test "no longer offers sign out from the profile (moved to settings)" do
    sign_in_as users(:one)

    get profile_path

    assert_select ".app-content form[action=?][method=?]", session_path, "post", false
  end

  test "updates personal data" do
    user = users(:one)
    sign_in_as user

    patch profile_path, params: { user: {
      name: "Mario", sex: "male", date_of_birth: "1990-05-12", height_cm: "178", weight_kg: "74.5"
    } }

    assert_redirected_to profile_path
    user.reload
    assert_equal "Mario", user.name
    assert_equal "male", user.sex
    assert_equal 178, user.height_cm
    assert_in_delta 74.5, user.weight_kg.to_f, 0.001
    assert_equal Date.new(1990, 5, 12), user.date_of_birth
  end

  test "rejects a future date of birth and changes nothing" do
    user = users(:one)
    sign_in_as user

    patch profile_path, params: { user: { date_of_birth: (Date.current + 1).iso8601 } }

    assert_response :unprocessable_entity
    assert_nil user.reload.date_of_birth
  end

  test "requires authentication" do
    get profile_path

    assert_redirected_to new_registration_path
  end
end
