# frozen_string_literal: true

class CouponCodesProductsValidator < ActiveModel::Validator
  def validate(record)
    return record.errors.add(:base, 'You must select at-least one product.') if record.product_ids.blank?

    true
  end
end
