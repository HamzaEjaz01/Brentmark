# frozen_string_literal: true

class UnencryptLineItem < ActiveRecord::Migration[6.0]
  def change
    change_table :line_items, bulk: true do |t|
      t.integer :unencrypt_quantity, default: 0, null: false
      t.integer :unencrypt_coupon_discount, default: 0
      t.float :unencrypt_unit_price
      t.float :unencrypt_on_boarding_price
    end
  end
end
