# frozen_string_literal: true

class ProductExpiryValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true if record.publication?

    record.errors.add(:base, 'Product must have on oarding and renewal expiries') if value.blank?
  end
end
