# frozen_string_literal: true

class UserCouponCode < ApplicationRecord
  belongs_to :user
  belongs_to :coupon_code

  def can_redeem?
    redeemed_times < coupon_code.redeem_times
  end
end
