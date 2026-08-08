class MealItem < ApplicationRecord
  UNITS = %w[ g ml unit ].freeze
  # A food's reference maps to the item's unit when we snapshot it.
  SERVING_UNIT = { "weight" => "g", "volume" => "ml", "unit" => "unit" }.freeze

  belongs_to :meal_entry, inverse_of: :meal_items
  belongs_to :food, optional: true

  enum :unit, UNITS.index_with(&:itself), validate: { allow_nil: true }

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true
  validates :calories, :protein_g, :carbs_g, :fat_g,
            numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  # A user can only link their own foods (food_id arrives from the form).
  validate :food_owned_by_entry_user

  # When linked to a food, capture its name and values onto the item so the entry
  # stays self-contained (US-07). This is the one real piece of logic in the meal
  # diary; deleting the food later only nulls the link, never the snapshot.
  before_validation :snapshot_from_food, on: :create

  def linked?
    food_id.present?
  end

  private
    def snapshot_from_food
      return if food.nil?

      self.name = food.name if name.blank?
      self.calories = food.calories if calories.nil?
      self.protein_g = food.protein_g if protein_g.nil?
      self.carbs_g = food.carbs_g if carbs_g.nil?
      self.fat_g = food.fat_g if fat_g.nil?
      self.unit = SERVING_UNIT[food.serving_kind] if unit.nil? && food.serving_kind
    end

    def food_owned_by_entry_user
      return if food.nil? || meal_entry.nil?

      errors.add(:food, :invalid) unless food.user_id == meal_entry.user_id
    end
end
