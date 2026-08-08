class CreateTrainingProfiles < ActiveRecord::Migration[8.1]
  def change
    # The user's training context for nutrition (not exercise programming): a
    # free-text summary plus optional detailed blocks, 1-1 with the user. See
    # docs/planning/plan-manual-features-refactor.md.
    create_table :training_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.text :notes

      t.timestamps
    end
  end
end
