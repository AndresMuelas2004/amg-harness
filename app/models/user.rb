class User < ApplicationRecord
  # Validations are ours (below): a user is authenticatable by password and/or a
  # linked Google identity, so password presence is conditional, not required.
  has_secure_password validations: false
  has_many :sessions, dependent: :destroy
  has_many :identities, dependent: :destroy
  has_many :foods, dependent: :destroy
  has_many :meal_entries, dependent: :destroy
  has_many :chats, dependent: :destroy
  # Eating profile (tastes, allergens, health notes), held in the food section.
  has_one :dietary_profile, dependent: :destroy
  # Training context (free-text notes + optional detailed blocks). The blocks are
  # reached through the profile so they can be scoped like any other owned record
  # (Current.user.training_blocks.find(...)).
  has_one :training_profile, dependent: :destroy
  has_many :training_blocks, through: :training_profile

  # Optional profile data — context for the agent, never required. `goal` is
  # stored here but chosen from the Home hub's Objetivo selector (not the profile
  # screen, not Theory).
  enum :sex, { female: "female", male: "male", other: "other" }, validate: { allow_nil: true }
  enum :goal, { balanced: "balanced", bulk: "bulk", cut: "cut" }, validate: { allow_nil: true }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ->(name) { name.strip.presence }

  validates :email_address, presence: true, uniqueness: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8, maximum: 72 }, confirmation: true, allow_blank: true
  validates :language, inclusion: { in: %w[ en es ] }
  validates :height_cm, numericality: { only_integer: true, greater_than: 0, less_than: 300 }, allow_nil: true
  validates :weight_kg, numericality: { greater_than: 0, less_than: 700 }, allow_nil: true
  validate :date_of_birth_in_the_past
  validate :authenticatable, on: :create

  private
    # Must be able to sign in somehow: a password or a linked identity.
    def authenticatable
      return if password_digest.present? || identities.any?

      errors.add(:password, :blank)
    end

    def date_of_birth_in_the_past
      return if date_of_birth.blank?

      errors.add(:date_of_birth, :future) if date_of_birth >= Date.current
    end
end
