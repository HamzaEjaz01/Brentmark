class EncryptCouponCode < ActiveRecord::Migration[6.0]
  def change
    add_column :coupon_codes, :discount_value_ciphertext, :text
    add_column :coupon_codes, :redeem_times_ciphertext, :text
    add_column :coupon_codes, :code_ciphertext, :text

    add_column :coupon_codes, :discount_value_bidx, :string
    add_column :coupon_codes, :redeem_times_bidx, :string
    add_column :coupon_codes, :code_bidx, :string

    Lockbox.migrate(CouponCode)
    BlindIndex.backfill(CouponCode)
  end
end
