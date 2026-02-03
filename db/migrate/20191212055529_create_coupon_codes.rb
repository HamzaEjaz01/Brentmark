class CreateCouponCodes < ActiveRecord::Migration[6.0]
  def change
    create_table :coupon_codes do |t|
      t.string :code, null: false, index: true
      t.integer :discount_type, default: 0, null: false
      t.integer :discount_value, default: 0, null: false
      t.boolean :is_active, default: true
      t.datetime :expiry

      t.timestamps
    end
  end
end
