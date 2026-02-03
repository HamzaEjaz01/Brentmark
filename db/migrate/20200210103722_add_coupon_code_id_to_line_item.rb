class AddCouponCodeIdToLineItem < ActiveRecord::Migration[6.0]
  def change
    add_reference :line_items, :coupon_code
    add_column :line_items, :coupon_discount, :integer, default: 0
  end
end
