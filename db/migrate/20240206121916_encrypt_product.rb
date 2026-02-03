class EncryptProduct < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :title_ciphertext, :text
    add_column :products, :acronym_ciphertext, :text
    add_column :products, :renewal_price_ciphertext, :text
    add_column :products, :sales_price_ciphertext, :text
    add_column :products, :discount_price_ciphertext, :text
    add_column :products, :on_boarding_price_ciphertext, :text
    add_column :products, :one_month_price_ciphertext, :text
    add_column :products, :link_ciphertext, :text
    add_column :products, :qb_sales_item_id_ciphertext, :text
    add_column :products, :qb_sales_account_id_ciphertext, :text
    add_column :products, :qb_renewal_account_id_ciphertext, :text
    add_column :products, :qb_renewal_item_id_ciphertext, :text
    add_column :products, :short_description_ciphertext, :text
    add_column :products, :renewal_expiry_ciphertext, :text
    add_column :products, :on_boarding_expiry_ciphertext, :text
    add_column :products, :discount_price_quantity_ciphertext, :text
    add_column :products, :is_active_ciphertext, :text

    add_column :products, :title_bidx, :string
    add_column :products, :acronym_bidx, :string
    add_column :products, :renewal_price_bidx, :string
    add_column :products, :sales_price_bidx, :string
    add_column :products, :discount_price_bidx, :string
    add_column :products, :on_boarding_price_bidx, :string
    add_column :products, :one_month_price_bidx, :string
    add_column :products, :link_bidx, :string
    add_column :products, :qb_sales_item_id_bidx, :string
    add_column :products, :qb_sales_account_id_bidx, :string
    add_column :products, :qb_renewal_account_id_bidx, :string
    add_column :products, :qb_renewal_item_id_bidx, :string
    add_column :products, :short_description_bidx, :string
    add_column :products, :renewal_expiry_bidx, :string
    add_column :products, :on_boarding_expiry_bidx, :string
    add_column :products, :discount_price_quantity_bidx, :string
    add_column :products, :is_active_bidx, :string
    add_index :products, :title_bidx, unique: true

    Lockbox.migrate(Product)
    BlindIndex.backfill(Product)
  end
end
