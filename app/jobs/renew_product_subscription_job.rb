# frozen_string_literal: true

class RenewProductSubscriptionJob < ApplicationJob
  def perform(subscriptions)
    subscriptions.size > 1 && user_product_version_service
      .bulk_renew_subscriptions(user_product_versions: subscriptions, by_admin: true)

    subscriptions.size == 1 && user_product_version_service
      .renew_subscription(user_product_version: subscriptions.first, by_admin: true)

    SubscriptionMailer.product_licenses_renewed(subscriptions).deliver_later

  rescue StandardError => exception
    Rollbar.error(exception, env: Rails.env)

    false
  end

  private

  def user_product_version_service
    @user_product_version_service ||= UserProductVersionService.new
  end
end
