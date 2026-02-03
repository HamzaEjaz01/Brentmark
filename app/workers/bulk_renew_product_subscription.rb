# frozen_string_literal: true

class BulkRenewProductSubscription
  include Sidekiq::Worker
  sidekiq_options retry: false

  def perform
    user_product_versions = UserProductVersion.includes(:user, :payment).active
                                              .where(autorenew: true)
                                              .where(users: { payment_method: 'credit_card', auto_billing: true })
                                              .where('DATE(expiry) = ?', Time.zone.today)
                                              .where.not(
                                                id: UserProductVersion
                                                    .joins(:line_item)
                                                    .joins('INNER JOIN payments ON payments.id = line_items.payment_id')
                                                    .where('payments.created_at > ?', 30.days.ago)
                                              )

    return if user_product_versions.blank?

    user_product_versions.group_by(&:user_id).each do |_collection_info, subscriptions|
      next unless subscriptions.first.user.valid_credit_card?

      RenewProductSubscriptionJob.perform_later(subscriptions)
    end
  end
end
