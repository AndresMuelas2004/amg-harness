class TrainingBlock < ApplicationRecord
  # Days of the week, stored as English keys (readable for the agent); labels come
  # from t("training_profiles.days.<key>"). Order is Monday-first.
  DAYS = %w[mon tue wed thu fri sat sun].freeze

  belongs_to :training_profile

  normalizes :name, with: ->(name) { name.strip }
  # Drop blanks (the form ships a hidden "" so deselecting all clears it) and dupes.
  normalizes :days, with: ->(list) { Array(list).reject(&:blank?).uniq }

  # Each block is saved on its own, so a nameless one would be an unidentifiable
  # row: the name is what the user (and the agent) reads it by. Everything else
  # stays optional.
  validates :name, presence: true
  validate :days_within_known_set

  private
    def days_within_known_set
      return if (days - DAYS).empty?

      errors.add(:days, :inclusion)
    end
end
