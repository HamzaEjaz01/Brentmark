class ChangeDefaultValueForDiscountTypeFromCouponCodes < ActiveRecord::Migration[6.0]
  def change
    change_column_default(:coupon_codes, :discount_type, from: 0, to: nil)
  end
end
