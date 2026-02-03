# frozen_string_literal: true

class RenewalReminder
  include Sidekiq::Worker
  def perform
    month_range = Time.zone.now.next_day(30).beginning_of_day..Time.zone.now.next_day(30).end_of_day
    three_days_range = Time.zone.now.next_day(3).beginning_of_day..Time.zone.now.next_day(3).end_of_day

    send_notifications(month_range, 30)
    send_notifications(three_days_range, 3)
    post_expiry_send_notifications(30)
  end

  def send_notifications(date_range, days)
    UserProductVersion.fetch_entries(date_range).group_by(&:user_id)
    .each do |_, user_product_versions|
      SubscriptionMailer.renewal_reminder(user_product_versions.pluck(:id), days).deliver_later
    end

  def post_expiry_send_notifications(days)
    UserProductVersion.filter_by_status('expired')
    .filter_by_subscription_expiry(days)
    .group_by(&:user_id)
    .each do |_, user_product_versions|
      SubscriptionMailer.renewal_reminder_after_expiry(user_product_versions.pluck(:id), days).deliver_later
    end
  end

  end
end
