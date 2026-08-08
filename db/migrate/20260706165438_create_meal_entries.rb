class CreateMealEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :meal_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.datetime :eaten_at, null: false
      t.text :description
      # Optional: breakfast/lunch/snack/dinner/other. Orders the day and gives
      # the agent context; never required.
      t.string :meal_type

      t.timestamps
    end

    add_index :meal_entries, [ :user_id, :eaten_at ]
  end
end
