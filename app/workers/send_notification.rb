# frozen_string_literal: true

class SendNotification
  include Sidekiq::Worker

  def perform(notification_id)
    notification = Notification.find_by(id: notification_id)
    return if notification.blank? || !notification&.is_active

    return create_user_notifications(User.client, notification) if notification.notify_all_users

    all_products = Product.where(id: notification.product_ids)
    users = product_users(all_products)
    create_user_notifications(users, notification)
  end

  def product_users(product_ids)
    user_ids = UserProductVersion.active.where(product_id: product_ids).pluck(:user_id)
    user_ids << ProductLicense.where(product_id: product_ids).pluck(:user_id)
    user_ids = user_ids.flatten.uniq

    User.where(id: user_ids)
  end

  def create_user_notifications(users, notification)
    ActiveRecord::Base.transaction do
      users.find_each do |user|
        notification_created = user.notifications.include?(notification)

        unless notification_created
          user.notifications << notification
          transmit_notification(user)
        end

        if notification.send_email && user_subscribed?(notification, user)
          NotificationMailer.notification_email(notification, user).deliver_later
        end
      end

      notification.update_attribute(:sent, true)
    end
  end

  def transmit_notification(user)
    notification_list = ApplicationController.render(partial: 'notifications/notification_list',
                                                     locals: { notifications: user.fetch_user_notifications })
    notifications_dropdown = ApplicationController.render(partial: 'layouts/dashboard/notifications_dropdown',
                                                      locals: { current_user: user })

    ActionCable.server.broadcast 'notification_channel', notification_list: notification_list,
                                                         notifications_dropdown: notifications_dropdown,
                                                         user_id: user.id
  end

  def user_subscribed?(notification, user)
    signature = notification.signature

    if notification.marketing?
      (user.curator_marketing_email? && (signature.curator? || signature.both?)) || (user.portal_marketing_email? && (signature.brentmark? || signature.both?))
    else
      (user.curator_product_email? && (signature.curator? || signature.both?)) || (user.portal_product_email? && (signature.brentmark? || signature.both?))
    end
  end
end
