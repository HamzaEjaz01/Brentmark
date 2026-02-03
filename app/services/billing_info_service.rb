# frozen_string_literal: true

class BillingInfoService
  def initialize(billing_info: nil)
    @billing_info = billing_info
  end

  def create(attrs:)
    billing_info = BillingInfo.new(attrs)
    return billing_info.errors unless billing_info.save!

    billing_info
  end

  def create_or_update(user:, attrs:)
    billing_info = user.billing_info || BillingInfo.new(user: user)
    billing_info.assign_attributes(attrs)

    raise ExceptionHandler::ServiceError, billing_info.errors.full_messages.to_sentence unless billing_info.save

    billing_info
  end

  def update(attrs:)
    @billing_info.assign_attributes(attrs)
    return @billing_info.errors unless @billing_info.save!

    @billing_info
  end
end
