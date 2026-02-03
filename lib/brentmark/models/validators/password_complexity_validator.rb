# frozen_string_literal: true

class PasswordComplexityValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.blank?

    record.errors.messages.delete(:password)
    rules = {
      ' must contain at least one letter' => /[A-Za-z]+/,
      ' must contain at least one digit' => /\d+/,
      ' must contain at least one special character' => /[^A-Za-z0-9]+/
    }

    rules.each { |message, regex| record.errors.add(attribute, message) unless value.match(regex) }
    record.errors.add(attribute, 'must have at-least 8 characters') if value.size < User::PASSWORD_MIN_LENGTH
  end
end
