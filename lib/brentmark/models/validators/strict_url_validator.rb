# frozen_string_literal: true

class StrictUrlValidator < ActiveModel::EachValidator
  def self.compliant?(value)
    uri = URI.parse(value)
    uri.is_a?(URI::HTTP) && !uri.host.nil?
  rescue URI::InvalidURIError
    false
  end

  def validate_each(record, attribute, value)
    return if value.blank? || self.class.compliant?(value)

    record.errors.add(attribute, 'is not a valid URL')
  end
end
