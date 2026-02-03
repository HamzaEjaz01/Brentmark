# frozen_string_literal: true

class OnBoardingPriceValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true unless record.desktop_app? || record.web_app?
    return record.errors.add(:base, 'Desktop Product must have Onboarding price') if value.blank?

    record.errors.add(:base, 'Onboarding price must be greater or equal to the renewal price') if value < record.renewal_price
  end
end
