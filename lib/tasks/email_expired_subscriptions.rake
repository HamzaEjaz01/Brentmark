# frozen_string_literal: true

desc 'Send Renewal Reminder Email To Users with Subscriptions Expired for 30 Days or More'

task email_expired_subscriptions: :environment do
  UserProductVersion.filter_by_status('expired')
  .select{ |item| (((Time.zone.now - item.expiry)/86400).to_i) >= 30 }
  .group_by(&:user_id)
  .each do |_, user_product_versions|
    SubscriptionMailer.renewal_reminder_after_expiry(user_product_versions.pluck(:id), 30).deliver_now
  end
end
