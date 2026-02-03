# frozen_string_literal: true

class UnencryptPayment < ActiveRecord::Migration[6.0]
  def change
    change_table :payments, bulk: true do |t|
      t.string :unencrypt_order_number
      t.float :unencrypt_sub_total
      t.float :unencrypt_total
      t.float :unencrypt_sales_tax, default: 0.0
      t.boolean :unencrypt_soft_delete, default: false
    end
  end
end
