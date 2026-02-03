class EncryptUserCouponCode < ActiveRecord::Migration[6.0]
  def change
    add_column :user_coupon_codes, :redeemed_times_ciphertext, :text

    add_column :user_coupon_codes, :redeemed_times_bidx, :string

    Lockbox.migrate(UserCouponCode)
    BlindIndex.backfill(UserCouponCode)
  end
end
