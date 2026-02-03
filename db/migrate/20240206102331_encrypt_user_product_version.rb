class EncryptUserProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :license_ciphertext, :text

    add_column :user_product_versions, :license_bidx, :string

    Lockbox.migrate(UserProductVersion)
    BlindIndex.backfill(UserProductVersion)
  end
end
