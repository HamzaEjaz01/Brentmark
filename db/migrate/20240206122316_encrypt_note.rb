class EncryptNote < ActiveRecord::Migration[6.0]
  def change
    add_column :notes, :subject_ciphertext, :text
    add_column :notes, :content_ciphertext, :text

    add_column :notes, :subject_bidx, :string
    add_column :notes, :content_bidx, :string

    Lockbox.migrate(Note)
    BlindIndex.backfill(Note)
  end
end
