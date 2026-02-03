# frozen_string_literal: true

class BulkRenewWorker
  include Sidekiq::Worker

  def perform(user_product_version_ids, payment_method, by_admin = false)
    user_product_versions = UserProductVersion.where(id: user_product_version_ids)
    params = { user_product_versions: user_product_versions, by_admin: by_admin }

    if payment_method.to_sym == :credit_card
      user_product_version_service.bulk_renew_subscriptions(params)
    else
      params = params.merge(generate_qb_invoice: !by_admin)
      user_product_version_service.bulk_renew_manual_subscriptions(params)
    end
    rescue StandardError => e
      SubscriptionMailer.error_notification(user_product_versions.first, e.message).deliver_later
  end

  def user_product_version_service
    @user_product_version_service ||= UserProductVersionService.new
  end
end
