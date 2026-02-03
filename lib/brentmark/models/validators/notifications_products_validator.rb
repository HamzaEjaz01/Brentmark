# frozen_string_literal: true

class NotificationsProductsValidator < ActiveModel::Validator
  def validate(record)
    return true if record.notify_all_users
    return record.errors.add(:base, 'You must select at-least one product') if record.product_ids.blank?

    true
  end
end
