class AddActiveDateToCouponCode < ActiveRecord::Migration[6.0]
  def change
    add_column :coupon_codes, :active_from, :datetime
    remove_column :coupon_codes, :is_active, :boolean, default: true
  end
end
