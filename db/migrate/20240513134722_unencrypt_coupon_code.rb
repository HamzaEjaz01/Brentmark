# frozen_string_literal: true

class UnencryptCouponCode < ActiveRecord::Migration[6.0]
  def change
    change_table :coupon_codes, bulk: true do |t|
      t.integer :unencrypt_discount_value, default: 0, null: false
      t.integer :unencrypt_redeem_times, default: 1, null: false
    end
  end
end
