# frozen_string_literal: true

class SendScheduleNotification
  include Sidekiq::Worker

  def perform
    notification_ids = Notification
                       .where(sent: false,
                              publish_at: Time.zone.now.beginning_of_minute..Time.zone.now.end_of_minute)
                       .pluck(:id)
    return if notification_ids.blank?

    notification_ids.each do |notification_id|
      SendNotification.perform_async(notification_id)
    end
  end
end
