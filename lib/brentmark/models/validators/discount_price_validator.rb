# frozen_string_literal: true

class DiscountPriceValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true if value.blank?
    return record.errors.add(attribute, 'is not in valid range') unless (value).in?(0..999_999)

    record.errors.add(attribute, 'must be less than renewal price') if value >= record.renewal_price
    return if record.sales_price.blank?

    record.errors.add(attribute, 'must be less than sales price') if value >= record.sales_price
  end
end
