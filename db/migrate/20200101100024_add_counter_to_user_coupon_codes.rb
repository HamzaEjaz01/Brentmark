class AddCounterToUserCouponCodes < ActiveRecord::Migration[6.0]
  def change
    add_column :user_coupon_codes, :redeemed_times, :integer, default: 0, null: false
    add_column :coupon_codes, :redeem_times, :integer, default: 1, null: false
    remove_column :user_coupon_codes, :status, :integer
  end
end
