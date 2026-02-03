# frozen_string_literal: true

class SendManualInvoiceJob < ApplicationJob
  def perform(subscriptions)
    user = subscriptions.first.user
    return unless Quickbooks::CustomerService.new.active?(user: user)

    subscriptions.size == 1 && user_product_version_service
      .renew_manual_subscription(user_product_version: subscriptions.first, by_reminder_worker: true)

    subscriptions.size > 1 && user_product_version_service
      .bulk_renew_manual_subscriptions(user_product_versions: subscriptions, by_reminder_worker: true)

  rescue StandardError => exception
    Rollbar.error(exception, env: Rails.env)

    false
  end

  def user_product_version_service
    @user_product_version_service ||= UserProductVersionService.new
  end
end
