require "test_helper"

class GoalsControllerTest < ActionDispatch::IntegrationTest
  test "updates the goal and persists it" do
    user = users(:one)
    sign_in_as user

    patch goal_path, params: { user: { goal: "bulk" } }

    assert_redirected_to root_path
    assert_equal "bulk", user.reload.goal
  end

  test "rejects an unknown goal and changes nothing" do
    user = users(:one)
    user.update!(goal: "cut")
    sign_in_as user

    patch goal_path, params: { user: { goal: "nonsense" } }

    assert_redirected_to root_path
    assert_equal "cut", user.reload.goal
  end

  test "requires authentication" do
    patch goal_path, params: { user: { goal: "bulk" } }

    assert_redirected_to new_registration_path
  end
end
