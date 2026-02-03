# frozen_string_literal: true

class CardNumberValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.blank? || record.card_type.blank?

    detector = CreditCardValidations::Detector.new(value)
    card_type = CREDIT_CARD_TYPE_MAPPING[record.card_type.downcase]

    record.errors.add(attribute, :invalid_card_format_error, options) unless detector.valid?(card_type)
  end
end
