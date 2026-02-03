class EncryptQbCredential < ActiveRecord::Migration[6.0]
  def change
    add_column :qb_credentials, :access_token_ciphertext, :text
    add_column :qb_credentials, :refresh_token_ciphertext, :text

    add_column :qb_credentials, :access_token_bidx, :string
    add_column :qb_credentials, :refresh_token_bidx, :string

    Lockbox.migrate(QbCredential)
    BlindIndex.backfill(QbCredential)
  end
end
