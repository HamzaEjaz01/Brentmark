# frozen_string_literal: true

class CouponCodeProduct < ApplicationRecord
  belongs_to :product
  belongs_to :coupon_code
end
