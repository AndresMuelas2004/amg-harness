class MealEntry < ApplicationRecord
  # The canonical order of a day, and a sensible default hour per type (used when
  # the user doesn't set an exact time — time is not a manual field).
  MEAL_TYPES = %w[ breakfast lunch snack dinner ].freeze
  DEFAULT_HOURS = { "breakfast" => 8, "lunch" => 14, "snack" => 17, "dinner" => 21 }.freeze

  belongs_to :user
  has_many :meal_items, dependent: :destroy, inverse_of: :meal_entry
  accepts_nested_attributes_for :meal_items, allow_destroy: true,
    reject_if: ->(attrs) { attrs[:name].blank? && attrs[:food_id].blank? }

  enum :meal_type, MEAL_TYPES.index_with(&:itself), validate: { allow_nil: true }

  normalizes :title, with: ->(title) { title.strip }

  validates :title, :eaten_at, presence: true

  scope :for_day, ->(day) { where(eaten_at: day.all_day) }

  # The distinct calendar days (in the app zone) within `month` that have at
  # least one entry — the days the calendar marks. `month` is any date in the
  # month; multiple entries on one day collapse to a single date.
  def self.days_with_entries(month)
    range = month.beginning_of_month.beginning_of_day..month.end_of_month.end_of_day
    where(eaten_at: range).pluck(:eaten_at).map { |at| at.in_time_zone.to_date }.to_set
  end
  # The day reads by meal type (breakfast → … → other, then untyped), not by
  # clock; creation order breaks ties.
  scope :ordered, -> {
    order(
      Arel.sql("CASE meal_type WHEN 'breakfast' THEN 0 WHEN 'lunch' THEN 1 WHEN 'snack' THEN 2 WHEN 'dinner' THEN 3 ELSE 4 END"),
      :created_at
    )
  }

  # The date comes from the day being viewed; the time is auto-derived from the
  # meal type (stored for the agent, never typed by the user).
  def default_eaten_at(date)
    Time.zone.local(date.year, date.month, date.day, DEFAULT_HOURS.fetch(meal_type, 12))
  end
end
