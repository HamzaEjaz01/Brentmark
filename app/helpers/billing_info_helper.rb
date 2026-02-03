# frozen_string_literal: true

module BillingInfoHelper
  def resource_name
    :billing_info
  end

  def fetch_resource(resource)
    resource || BillingInfo.new
  end

  def fetch_billing_info_city(billing_info, user)
    state = billing_info.state.presence || user.state
    BillingInfo.fetch_us_information('city', state)
  end
end
