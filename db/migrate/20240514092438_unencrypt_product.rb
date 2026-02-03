# frozen_string_literal: true

class UnencryptProduct < ActiveRecord::Migration[6.0]
  def change
    change_table :products, bulk: true do |t|
      add_unencrypted_columns(t)
      add_unencrypted_default_columns(t)
    end
  end

  private

  def add_unencrypted_columns(table)
    table.string :unencrypt_title
    table.string :unencrypt_acronym
    table.float :unencrypt_renewal_price
    table.float :unencrypt_sales_price
    table.float :unencrypt_discount_price
    table.float :unencrypt_on_boarding_price
    table.float :unencrypt_one_month_price
    table.string :unencrypt_link
    table.string :unencrypt_qb_sales_item_id
    table.longtext :unencrypt_short_description
    table.integer :unencrypt_renewal_expiry
    table.integer :unencrypt_on_boarding_expiry
    table.integer :unencrypt_discount_price_quantity
    table.boolean :unencrypt_is_active, default: true, null: false
  end

  def add_unencrypted_default_columns(table)
    table.string :unencrypt_qb_sales_account_id, default: ''
    table.string :unencrypt_qb_renewal_account_id, default: ''
    table.string :unencrypt_qb_renewal_item_id, default: ''
  end
end
