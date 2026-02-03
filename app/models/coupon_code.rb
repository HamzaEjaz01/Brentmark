# frozen_string_literal: true

class CouponCode < ApplicationRecord
  blind_index :code
  has_encrypted :code, type: :string

  validates :code, :discount_type, :discount_value, presence: true
  validates :code, uniqueness: true
  validate :validate_times
  validates_with CouponCodesProductsValidator
  validates :active_from_before_type_cast, coupon_date_time: true
  validates :expiry_before_type_cast, coupon_date_time: true

  enum discount_type: {
    percentage: 0,
    cash: 1
  }

  has_many :coupon_code_products, dependent: :destroy
  has_many :products, through: :coupon_code_products

  private

  def validate_times
    if expiry.present? && active_from.present? && expiry < active_from
      errors[:base] << 'Expiry needs to be greater than Active From time'
    end

    errors[:base] << 'Expiry needs to be in future' if expiry.present? && expiry < Time.current
  end
end
