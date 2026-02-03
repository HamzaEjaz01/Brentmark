class EncryptBulletin < ActiveRecord::Migration[6.0]
  def change
    add_column :bulletins, :recently_added_ciphertext, :text

    add_column :bulletins, :recently_added_bidx, :string

    Lockbox.migrate(Bulletin)
    BlindIndex.backfill(Bulletin)
  end
end
