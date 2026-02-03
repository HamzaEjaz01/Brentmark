class CreateCouponCodeProducts < ActiveRecord::Migration[6.0]
  def change
    create_table :coupon_code_products do |t|
      t.references :coupon_code
      t.references :product

      t.timestamps
    end
  end
end
