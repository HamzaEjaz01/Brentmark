# frozen_string_literal: true

class SaleEndDateValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true if value.blank? || record.sale_start_date.blank?

    record.errors.add(attribute, 'must be after the sale start date') if value < record.sale_start_date
  end
end
