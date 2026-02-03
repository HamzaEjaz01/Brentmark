# frozen_string_literal: true

class ManualRenewalReminder
  include Sidekiq::Worker

  def perform
    date = Time.zone.today.next_day(3)

    send_reminder(subscriptions_with_expiry(date))
  end

  private

  def subscriptions_with_expiry(date)
    UserProductVersion
      .includes(:user)
      .active
      .where.not(users: { payment_method: 'credit_card' })
      .where('DATE(expiry) = ? ', date)
  end

  def send_reminder(user_product_versions)
    return if user_product_versions.blank?

    user_product_versions.group_by(&:user_id).each do |_collection_info, subscriptions|
      SubscriptionMailer.manual_renewal_reminder(subscriptions).deliver_later
    end
  end
end
