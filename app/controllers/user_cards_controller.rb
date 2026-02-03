# frozen_string_literal: true

class UserCardsController < ApplicationController
  before_action :authenticate_user!
  before_action :fetch_resource, only: %i[create update]
  before_action :assign_card, only: %i[update destroy]
  before_action :validate_card, only: %i[create update]
  before_action :update_payment_method, only: %i[create update]

  rescue_from Quickbooks::Payments::Error, with: :handle_quickbooks_exception
  rescue_from ExceptionHandler::ServiceError, with: :handle_quickbooks_exception

  def create
    if @resource.credit_card? && @card.valid?
      card_management_service.create_card(body: user_card_params) do |success|
        success.call { respond_to { |format| format.js } }
      end
    end

    respond_to { |format| format.js }
  end

  def update
    @present_card_changes = @card.changes.present?

    if @resource.credit_card? && @card.valid? && @present_card_changes
      card_management_service
        .update_card(external_card_id: @card.external_card_id, body: user_card_params) do |success|
        success.call { respond_to { |format| format.js } }
      end
    end

    respond_to { |format| format.js }
  end

  def destroy
    @resource = User.find_by(id: params[:user_id])

    card_management_service.delete_card(external_card_id: @card.external_card_id) do |success|
      @resource.cash!
      success.call { respond_to { |format| format.js } }
    end
  end

  private

  def user_card_params
    params.require(:user_card).permit(:card_number, :card_exp_month, :card_exp_year, :cvc, :card_type, :user_id)
  end

  def payment_method_params
    params.require(:user).permit(:payment_method, :other_payment_method, :by_admin)
  end

  def assign_card
    @card = UserCard.find(params[:id])
  end

  def card_management_service
    @card_management_service ||= CardManagementService.new(user: @resource)
  end

  def handle_quickbooks_exception(exception)
    @resource = fetch_resource
    @card = @resource.user_card || @resource.build_user_card(user_card_params.except(:cvc))

    @card_service_error = exception.try(:error_data) ? exception.error_data[:error_text] : exception.message
    respond_to do |format|
      format.html { redirect_to edit_user_registration_path, alert: @card_service_error }
      format.js { render file: "user_cards/#{action_name}.js.erb" }
    end
  end

  def validate_card
    if @card.present? && @card.persisted?
      @card.assign_attributes(user_card_params)
    else
      @card = UserCard.new(user_card_params)
    end
  end

  def fetch_resource
    @resource = User.find_by(id: user_card_params[:user_id])
  end

  def update_payment_method
    @resource.assign_attributes(payment_method_params)
    @resource.save(validate: false)
  end
end
