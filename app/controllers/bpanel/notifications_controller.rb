# frozen_string_literal: true

module Bpanel
  class NotificationsController < BaseController
    before_action :accepted_portal_policy
    before_action :set_notification, only: %i[show edit update destroy activate copy]
    before_action :set_products, only: %i[new edit copy]
    before_action :format_datetime_params, only: %i[create update]
    before_action :restrict_update, only: %i[edit update]
    before_action :assign_signature, only: %i[new edit copy]

    def index
      @notifications = Notification.includes(:products).latest.page(params[:page]).per(Notification::PER_PAGE)
    end

    def show
      @products = @notification.products
    end

    def new
      @notification = Notification.new
    end

    def edit; end

    def create
      @notification = Notification.new(notification_params)

      if @notification.save
        send_notification

        redirect_to bpanel_notifications_path, notice: 'Notification successfully created.'
      else
        set_products
        assign_signature
        signature = @notification.signature
        @notification.signature_type = signature.curator? ? 0 : 1 if signature
        render :new
      end
    end

    def update
      if @notification.update(notification_params)
        send_notification

        redirect_to bpanel_notification_path(@notification), notice: 'Notification successfully updated.'
      else
        set_products
        render :edit
      end
    end

    def destroy
      @notification.update(is_active: false)
      redirect_to bpanel_notifications_path, notice: 'Notification successfully destroyed.'
    end

    def activate
      @notification.update(is_active: true)
      redirect_to bpanel_notifications_path, notice: 'Notification successfully activated.'
    end

    def copy
      product_ids = @notification.product_ids

      @notification = @notification.dup
      @notification.product_ids = product_ids
      @notification.publish_at = ''
      signature = @notification.signature
      @notification.signature_type = (signature.curator? || signature.both?) ? 0 : 1 if signature

      render :new
    end

    private

    def set_notification
      @notification = Notification.find(params[:id])
    end

    def notification_params
      params
        .require(:notification)
        .permit(:subject, :message, :send_email, :publish_at, :notify_all_users, :signature_id, :notification_type, product_ids: [])
    end

    def set_products
      @products = Product.shop_products
    end

    def format_datetime_params
      params[:notification][:publish_at] = datetime_db_format(params[:notification][:publish_at])
    end

    def restrict_update
      redirect_to bpanel_notifications_path, alert: 'You are not Authorized to Access this Page.' if @notification.sent
    end

    def send_notification
      return if @notification.publish_at.present?

      SendNotification.perform_async(@notification.id)
    end

    def assign_signature
      both = Signature.both
      @curator_signatures = Signature.curator +  both
      @brentmark_signatures = Signature.brentmark +  both
    end
  end
end
