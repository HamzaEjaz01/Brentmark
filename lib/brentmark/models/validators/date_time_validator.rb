# frozen_string_literal: true

class DateTimeValidator < ActiveModel::Validator
  def validate(record)
    return true if record.product.publication? || record.product.media?

    record.errors.add(:expiry, 'must be a valid datetime') unless (DateTime.parse(record.expiry.to_s) rescue false)
  end
end
