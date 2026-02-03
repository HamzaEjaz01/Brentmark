# frozen_string_literal: true

class UnencryptUserCouponCode < ActiveRecord::Migration[6.0]
  def change
    add_column :user_coupon_codes, :unencrypt_redeemed_times, :integer, default: 0, null: false
  end
end
