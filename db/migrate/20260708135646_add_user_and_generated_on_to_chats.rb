class AddUserAndGeneratedOnToChats < ActiveRecord::Migration[8.1]
  def change
    add_reference :chats, :user, null: false, foreign_key: true
    add_column :chats, :generated_on, :date, null: false

    # One chat per user per day (the agent is a daily thread).
    add_index :chats, [ :user_id, :generated_on ], unique: true
  end
end
