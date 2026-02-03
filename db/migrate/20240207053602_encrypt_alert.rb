class EncryptAlert < ActiveRecord::Migration[6.0]
  def change
    add_column :alerts, :title_ciphertext, :text
    add_column :alerts, :message_ciphertext, :longtext
    add_column :alerts, :general_ciphertext, :text

    add_column :alerts, :title_bidx, :string
    add_column :alerts, :message_bidx, :string
    add_column :alerts, :general_bidx, :string

    Lockbox.migrate(Alert)
    BlindIndex.backfill(Alert)
  end
end
