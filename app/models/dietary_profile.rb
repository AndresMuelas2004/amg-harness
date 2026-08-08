class DietaryProfile < ApplicationRecord
  # The 14 standard allergens (EU labelling), stored as English keys so the agent
  # can read them; labels come from t("dietary_profiles.allergens.<key>").
  ALLERGENS = %w[
    gluten crustaceans eggs fish peanuts soybeans milk nuts
    celery mustard sesame sulphites lupin molluscs
  ].freeze

  # The eight most commonly recognised of the fourteen — the only ones the form
  # shows up front (in this order); the rest sit behind a "more" disclosure.
  # A display split only: every allergen above stays valid.
  DEFAULT_ALLERGENS = %w[milk gluten eggs nuts peanuts fish crustaceans soybeans].freeze
  MORE_ALLERGENS = (ALLERGENS - DEFAULT_ALLERGENS).freeze

  belongs_to :user

  # Drop blanks (the form ships a hidden "" to allow clearing) and duplicates.
  normalizes :allergens, with: ->(list) { Array(list).reject(&:blank?).uniq }

  validate :allergens_within_known_set

  private
    def allergens_within_known_set
      return if (allergens - ALLERGENS).empty?

      errors.add(:allergens, :inclusion)
    end
end
