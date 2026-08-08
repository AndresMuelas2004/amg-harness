class TrainingProfile < ApplicationRecord
  belongs_to :user
  # Ordered by id so a freshly appended block keeps the position Turbo gave it.
  # Blocks are saved one by one through TrainingBlocksController, not nested here.
  has_many :training_blocks, -> { order(:id) }, dependent: :destroy, inverse_of: :training_profile
end
