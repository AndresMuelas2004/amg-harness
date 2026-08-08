class RenameFoodPhotoAttachments < ActiveRecord::Migration[8.1]
  # Food moved from `has_one_attached :photo` to `has_many_attached :photos`.
  # Re-point the existing attachment rows to the new association name. Forward-only
  # (dev data is trivial); there is no matching `down`.
  def up
    execute <<~SQL.squish
      UPDATE active_storage_attachments
      SET name = 'photos'
      WHERE record_type = 'Food' AND name = 'photo'
    SQL
  end
end
