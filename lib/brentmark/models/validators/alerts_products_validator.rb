# frozen_string_literal: true

class AlertsProductsValidator < ActiveModel::Validator
  def validate(record)
    return true if record.general?
    return record.errors.add(:base, 'You must select at-least one product') if record.product_ids.blank?

    true
  end
end
