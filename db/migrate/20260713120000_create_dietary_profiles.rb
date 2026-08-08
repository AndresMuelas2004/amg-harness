class CreateDietaryProfiles < ActiveRecord::Migration[8.1]
  def change
    # The user's whole eating profile as one AI-readable object (tastes +
    # allergens + health notes), 1-1 with the user. See
    # docs/planning/plan-manual-features-refactor.md.
    create_table :dietary_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      # Free-text likes/dislikes; the agent extracts them from prose.
      t.text :taste_notes
      # The 14 standard allergens, stored as their English keys (readable for the
      # agent), validated by inclusion. Free-text "otros" for anything else.
      t.string :allergens, array: true, default: []
      t.text :allergens_other
      t.text :health_notes

      t.timestamps
    end
  end
end
