# frozen_string_literal: true

class Api::V1::Curator::NotificationsController < Api::V1::ApplicationController
  before_action :set_bulletin, only: %i[show]
  before_action :set_user, only: %i[index show mark_notified
                                    bulk_read recent_notifications_count]
  before_action :set_membership_bulletins, only: %i[index bulk_read recent_notifications_count mark_notified]

  def index
    @bulletins = @bulletins.latest

    render json: BulletinSerializer.new(@bulletins, include: [:user_notifiable]).serializable_hash
  end

  def show
    @bulletin.acknowledged!

    render json: BulletinSerializer.new(@bulletin, include: [:user_notifiable]).serializable_hash
  end

  def bulk_read
    @bulletins.update_all(status: Bulletin::STATUSES[:acknowledged])

    render json: { :message => 'Bulk read completed'}, status: :ok
  end

  def mark_notified
    @bulletins.update_all(recently_added: false)

    render json: { :message => 'Mark notified successfully'}, status: :ok
  end

  def recent_notifications_count
    count = @bulletins.recently_added_notifications.count

    render json: { recent_notifications_count: count }, status: :ok
  end

  private

  def set_user
    @user = User.find_by(email: params[:email])

    render json: { :error => 'user not found'}, status: :not_found if @user.blank?
  end

  def mark_read
    Bulletin.mark_read(@user.id, @notification.id)
  end

  def set_bulletin
    @bulletin = Bulletin.find(params[:id])
  end

  def set_membership_bulletins
    @bulletins = Bulletin.fetch_notifications(@user.id, Notification.membership_notifications.ids)
  end
end
