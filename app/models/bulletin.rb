# frozen_string_literal: true

class Bulletin < ApplicationRecord
  STATUSES = {
    un_acknowledged: 'un_acknowledged',
    acknowledged: 'acknowledged'
  }.freeze

  enum status: STATUSES

  belongs_to :user
  belongs_to :user_notifiable, polymorphic: true

  scope :recently_added_notifications, -> { where(recently_added: true) }

  def self.fetch_notifications(user_id, notification_ids = nil)
    notifications = where(user_id: user_id, user_notifiable_type: 'Notification')

    return notifications.where(user_notifiable_id: notification_ids) if notification_ids.present?

    notifications
  end

  def self.mark_read(user_id, notification_id)
    Bulletin.find_by(user_id: user_id, user_notifiable_type: 'Notification', user_notifiable_id: notification_id).acknowledged!
  end
end
