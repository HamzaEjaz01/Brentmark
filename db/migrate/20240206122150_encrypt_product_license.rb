class EncryptProductLicense < ActiveRecord::Migration[6.0]
  def change
    add_column :product_licenses, :owner_license_ciphertext, :text

    add_column :product_licenses, :owner_license_bidx, :string

    Lockbox.migrate(ProductLicense)
    BlindIndex.backfill(ProductLicense)
  end
end
