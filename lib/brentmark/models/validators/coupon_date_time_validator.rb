# frozen_string_literal: true

class CouponDateTimeValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return true if value.blank?

    attribute_name = attribute.to_s.split('_')
    attribute_name = attribute_name.size == 5 ? [attribute_name[0], attribute_name[1]].join('_') : attribute_name[0]

    record.errors.add(attribute_name, 'must be a valid datetime') unless begin
                                                                            DateTime.parse(value.to_s)
                                                                         rescue StandardError
                                                                           false
                                                                          end
  end
end
