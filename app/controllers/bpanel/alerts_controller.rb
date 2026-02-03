# frozen_string_literal: true

module Bpanel
  class AlertsController < BaseController
    before_action :set_alert, only: %i[show edit update destroy activate]
    before_action :set_products, only: %i[new edit]
    before_action :format_datetime_params, only: %i[create update]
    before_action :validate_publish_at, only: %i[edit update]

    def index
      @alerts = Alert.includes(:products).latest.page(params[:page]).per(Alert::PER_PAGE)
    end

    def new
      @alert = Alert.new
    end

    def create
      @alert = Alert.new(alert_params)

      if @alert.save && @alert.generate_for_users
        redirect_to bpanel_alerts_path, notice: 'Alert Successfully Created.'
      else
        set_products
        render :new
      end
    end

    def show; end

    def edit; end

    def update
      if @alert.update(alert_params) && @alert.generate_for_users
        redirect_to bpanel_alert_path(@alert), notice: 'Alert Successfully Updated.'
      else
        set_products
        render :edit
      end
    end

    def destroy
      @alert.disabled!
      redirect_to bpanel_alerts_path, notice: 'Alert Successfully Destroyed.'
    end

    def activate
      @alert.active!
      redirect_to bpanel_alerts_path, notice: 'Alert Successfully Restored.'
    end

    private

    def set_alert
      @alert = Alert.find params[:id]
    end

    def alert_params
      params.require(:alert).permit(:message, :publish_at, :general, :title, product_ids: [])
    end

    def format_datetime_params
      params[:alert][:publish_at] = datetime_db_format(params[:alert][:publish_at])
    end

    def validate_publish_at
      return if @alert.to_be_published?

      redirect_to bpanel_alerts_path, alert: 'You are un-authorized to perform this action.'
    end

    def set_products
      @products = Product.shop_products
    end
  end
end
