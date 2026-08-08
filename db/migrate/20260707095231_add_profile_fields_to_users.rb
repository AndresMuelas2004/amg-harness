class AddProfileFieldsToUsers < ActiveRecord::Migration[8.1]
  def change
    # Optional personal data — context for the agent, never required.
    add_column :users, :name, :string
    add_column :users, :sex, :string
    add_column :users, :date_of_birth, :date
    add_column :users, :height_cm, :integer
    add_column :users, :weight_kg, :decimal, precision: 5, scale: 2
    # Stored here but chosen from Theory (balanced / bulk / cut).
    add_column :users, :goal, :string
  end
end
