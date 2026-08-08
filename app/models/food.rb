class Food < ApplicationRecord
  # Enough to cover the label plus the package from a couple of angles, which is
  # what Food::ExtractFromPhotos reads. The first one is the card image.
  MAX_PHOTOS = 4

  belongs_to :user
  has_many_attached :photos
  # A logged item keeps its own snapshot, so deleting a food never breaks history
  # (requirements US-07): the link is simply nulled.
  has_many :meal_items, dependent: :nullify

  # How the nutritional values are expressed. Optional (nil until the user picks
  # one) — like the values themselves, it can be filled later from a photo or the
  # agent. Stored as strings; labels come from t("foods.serving_kinds.<kind>").
  enum :serving_kind, { weight: "weight", volume: "volume", unit: "unit" },
       validate: { allow_nil: true }

  normalizes :name, with: ->(name) { name.strip }
  normalizes :brand, with: ->(brand) { brand.strip }

  validates :name, presence: true
  # Values are optional (captured from photo/agent, not required); when present
  # they must be non-negative.
  validates :calories, :protein_g, :carbs_g, :fat_g,
            :saturated_fat_g, :sugars_g, :fiber_g, :salt_g,
            numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  scope :by_name, -> { order(Arel.sql("LOWER(name)")) }

  # Whether any nutritional value has been captured yet.
  def values?
    [ calories, protein_g, carbs_g, fat_g,
      saturated_fat_g, sugars_g, fiber_g, salt_g ].any?(&:present?)
  end
end
