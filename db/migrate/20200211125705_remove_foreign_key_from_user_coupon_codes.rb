class RemoveForeignKeyFromUserCouponCodes < ActiveRecord::Migration[6.0]
  def change
    remove_reference :user_coupon_codes, :user, null: false, foreign_key: true
    remove_reference :user_coupon_codes, :coupon_code, null: false, foreign_key: true

    add_reference :user_coupon_codes, :user
    add_reference :user_coupon_codes, :coupon_code
  end
end
