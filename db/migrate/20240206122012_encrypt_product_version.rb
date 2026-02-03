class EncryptProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :product_versions, :name_ciphertext, :text
    add_column :product_versions, :version_ciphertext, :text

    add_column :product_versions, :name_bidx, :string
    add_column :product_versions, :version_bidx, :string

    Lockbox.migrate(ProductVersion)
    BlindIndex.backfill(ProductVersion)
  end
end
