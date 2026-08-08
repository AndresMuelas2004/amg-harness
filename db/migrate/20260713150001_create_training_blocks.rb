class CreateTrainingBlocks < ActiveRecord::Migration[8.1]
  def change
    # A detailed block within a training profile: a named routine with optional
    # day(s) of the week (mon..sun, stored as English keys for the agent) plus
    # schedule and frequency as free text.
    create_table :training_blocks do |t|
      t.references :training_profile, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.string :days, array: true, default: []
      t.string :schedule
      t.string :frequency

      t.timestamps
    end
  end
end
