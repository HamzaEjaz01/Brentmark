class EncryptSignature < ActiveRecord::Migration[6.0]
  def change
    add_column :signatures, :body_ciphertext, :text
    add_column :signatures, :footer_ciphertext, :text
    add_column :signatures, :title_ciphertext, :text

    add_column :signatures, :body_bidx, :string
    add_column :signatures, :footer_bidx, :string
    add_column :signatures, :title_bidx, :string

    Lockbox.migrate(Signature)
    BlindIndex.backfill(Signature)
  end
end
