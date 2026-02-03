class EncryptBillingInfo < ActiveRecord::Migration[6.0]
  def change
    add_column :billing_infos, :address_ciphertext, :text
    add_column :billing_infos, :city_ciphertext, :text
    add_column :billing_infos, :state_ciphertext, :text
    add_column :billing_infos, :zip_code_ciphertext, :text
    add_column :billing_infos, :country_ciphertext, :text

    add_column :billing_infos, :address_bidx, :string
    add_column :billing_infos, :city_bidx, :string
    add_column :billing_infos, :state_bidx, :string
    add_column :billing_infos, :zip_code_bidx, :string
    add_column :billing_infos, :country_bidx, :string

    Lockbox.migrate(BillingInfo)
    BlindIndex.backfill(BillingInfo)
  end
end
