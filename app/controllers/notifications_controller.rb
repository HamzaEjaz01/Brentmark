# frozen_string_literal: true

class NotificationsController < ApplicationController
  layout 'dashboard'

  before_action :authenticate_user!
  before_action :set_notification, only: %i[show]

  def index
    @notifications = current_user.fetch_user_notifications.page(params[:page]).per(Notification::PER_PAGE)
  end

  def show
    @bulletin = Bulletin.fetch_notifications(current_user.id).where(user_notifiable_id: @notification.id).first
    mark_read
  end

  def mark_notified
    current_user.bulletins.recently_added_notifications.update_all(recently_added: false)
  end

  def bulk_read
    current_user.bulletins.update_all(status: Bulletin::STATUSES[:acknowledged])

    respond_to { |format| format.js }
  end

  private

  def mark_read
    Bulletin.mark_read(current_user.id, @notification.id)
  end

  def set_notification
    @notification = Notification.find(params[:id])
  end
end
