class AddTextPositionToMealItems < ActiveRecord::Migration[8.1]
  # An inline reference is a meal_item linked to a food whose word(s) live inside
  # the meal's title; these mark the span it covers (nullable — free items and
  # legacy items have no position).
  def change
    add_column :meal_items, :text_start, :integer
    add_column :meal_items, :text_length, :integer
  end
end
