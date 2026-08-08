require "test_helper"

class Account::DeleteTest < ActiveSupport::TestCase
  test "destroys the user and their associated data in cascade" do
    user = users(:one)
    food = user.foods.create!(name: "Plátano")
    entry = user.meal_entries.create!(title: "Cena", eaten_at: Time.current)
    session = user.sessions.create!

    Account::Delete.call(user)

    assert_not User.exists?(user.id)
    assert_not Food.exists?(food.id)
    assert_not MealEntry.exists?(entry.id)
    assert_not Session.exists?(session.id)
  end

  test "destroys the user's linked identities" do
    user = users(:three)
    identity = identities(:google_only)

    Account::Delete.call(user)

    assert_not Identity.exists?(identity.id)
  end
end
