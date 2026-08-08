class AddGoogleIdentities < ActiveRecord::Migration[8.1]
  def change
    create_table :identities do |t|
      t.references :user, null: false, foreign_key: true
      t.string :provider, null: false
      t.string :uid, null: false

      t.timestamps
    end
    add_index :identities, %i[ provider uid ], unique: true

    # Google-only users have no password.
    change_column_null :users, :password_digest, true
  end
end
