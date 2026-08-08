class Chat < ApplicationRecord
  acts_as_chat

  belongs_to :user

  # The agent is a daily thread: one chat per user per calendar day.
  validates :generated_on, presence: true, uniqueness: { scope: :user_id }
end
