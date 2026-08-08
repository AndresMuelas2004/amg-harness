class AddDetailsToFoods < ActiveRecord::Migration[8.1]
  def change
    add_column :foods, :brand, :string
    add_column :foods, :description, :text
    add_column :foods, :saturated_fat_g, :decimal, precision: 7, scale: 2
    add_column :foods, :sugars_g, :decimal, precision: 7, scale: 2
    add_column :foods, :fiber_g, :decimal, precision: 7, scale: 2
    add_column :foods, :salt_g, :decimal, precision: 7, scale: 2
  end
end
