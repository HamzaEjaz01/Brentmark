# frozen_string_literal: true

class SalesPriceValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true if value.blank?

    record.errors.add(attribute, 'must be less than renewal price') if value >= record.renewal_price
  end
end
