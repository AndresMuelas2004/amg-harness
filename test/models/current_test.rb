require "test_helper"

class CurrentTest < ActiveSupport::TestCase
  teardown { Current.reset }

  test "user can be set directly (job context, no session)" do
    Current.user = users(:one)

    assert_equal users(:one), Current.user
  end

  test "user falls back to the session's user (request context)" do
    session = users(:two).sessions.create!
    Current.session = session

    assert_equal users(:two), Current.user
  end

  test "a directly set user takes precedence over the session" do
    Current.session = users(:two).sessions.create!
    Current.user = users(:one)

    assert_equal users(:one), Current.user
  end
end
