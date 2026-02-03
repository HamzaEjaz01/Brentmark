class CreateUserCouponCodes < ActiveRecord::Migration[6.0]
  def change
    create_table :user_coupon_codes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :coupon_code, null: false, foreign_key: true
      t.integer :status, default: 0, null: false

      t.timestamps
    end
  end
end
