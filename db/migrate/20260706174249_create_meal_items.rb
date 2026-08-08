class CreateMealItems < ActiveRecord::Migration[8.1]
  def change
    create_table :meal_items do |t|
      t.references :meal_entry, null: false, foreign_key: true
      t.string :name, null: false
      # Optional link to a catalog food (reuse). Nullified on food deletion so the
      # snapshot below survives as an annotation (US-07).
      t.references :food, foreign_key: true
      # Snapshot / captured values — copied from the food at log time, or filled
      # later by a photo/agent. No manual quantity in v1 (kept for the agent).
      t.decimal :quantity, precision: 8, scale: 2
      t.string :unit
      t.decimal :calories, precision: 7, scale: 2
      t.decimal :protein_g, precision: 7, scale: 2
      t.decimal :carbs_g, precision: 7, scale: 2
      t.decimal :fat_g, precision: 7, scale: 2

      t.timestamps
    end
  end
end
