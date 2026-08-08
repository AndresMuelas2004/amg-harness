class CreateFoods < ActiveRecord::Migration[8.1]
  def change
    create_table :foods do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      # Reference for the nutritional values: weight (per 100 g), volume
      # (per 100 ml) or unit (per 1 unit). Optional (nil until values are given).
      # See docs/planning/plan-milestone-2.md.
      t.string :serving_kind
      # Optional nutritional values — captured from a photo or the agent, not
      # required from the user (requirements rule 7). Per the serving_kind above.
      t.decimal :calories, precision: 7, scale: 2
      t.decimal :protein_g, precision: 7, scale: 2
      t.decimal :carbs_g, precision: 7, scale: 2
      t.decimal :fat_g, precision: 7, scale: 2

      t.timestamps
    end
  end
end
