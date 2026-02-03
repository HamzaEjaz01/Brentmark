# frozen_string_literal: true

class CheckoutController < ApplicationController
  before_action :authenticate_user!, except: %i[index coupon_verification]
  before_action :verify_user_presence, only: %i[index]
  before_action { flash.clear }
  before_action :reload_cart!, only: %i[index confirmation coupon_verification]
  rescue_from ExceptionHandler::ServiceError, with: :service_error
  rescue_from ExceptionHandler::CheckoutError, with: :checkout_error

  def index; end

  def coupon_verification
    new_cart if current_cart.blank?
    coupon_code = coupon_service.associate_coupon_to_user if current_user
    cart_service.assign_coupon_to_cart(coupon_code: coupon_code, code: params[:coupon_code])
    reload_cart!
  end

  def customer_information; end

  def billing_information
    user_profile_service.validate_profile
    user_profile_service.update_profile

    @billing_info = current_user.billing_info || BillingInfo.new
    @user_card = current_user.user_card || UserCard.new
  end

  def confirmation
    reload_cart!
    current_user.update(payment_method_params)

    billing_info_service.create_or_update(user: current_user, attrs: billing_info_params.to_hash)
    manage_quickbooks_account

    create_card if current_user.credit_card? && params[:user_card] && current_user.user_card.blank?

    @payment = payment_service.create_from_cart(cart_id: current_cart.id)
    reload_cart!

    redirect_to redirect_to_membership_content if redirect_after_check?
  end

  private

  def user_info_params
    params.require(:user).permit(
      :first_name, :last_name, :phone, :company_name, :address_line1, :address_line2,
      :city, :state, :zip_code, :country, :extension, :by_admin
    )
  end

  def payment_method_params
    params.require(:billing_info).permit(:payment_method, :by_admin)
  end

  def billing_info_params
    params.require(:billing_info).permit(:city, :state, :zip_code, :country, :address)
  end

  def payment_method_params
    params.require(:billing_info).permit(:payment_method, :by_admin)
  end

  def billing_info_service
    @billing_info_service ||= BillingInfoService.new
  end

  def user_card_params
    params.require(:user_card).permit(
      :name, :card_number, :card_expiry, :card_type, :cvc, :card_exp_month, :card_exp_year
    )
  end

  def user_card_service
    @user_card_service ||= UserCardService.new
  end

  def card_management_service
    @card_management_service ||= CardManagementService.new(user: current_user)
  end

  def user_profile_service
    @user_profile_service ||=
      UserProfileService.new(
        user: current_user, permitted_params: user_info_params.merge!(email: current_user.email)
      )
  end

  def coupon_service
    @coupon_service ||= CouponService.new(user: current_user, code: params[:coupon_code], cart: current_cart)
  end

  def cart_service
    @cart_service ||= CartService.new(user: current_user, cart: current_cart)
  end

  def payment_service
    @payment_service ||= PaymentService.new(controller: 'checkout', true_user: true_user)
  end

  def create_card
    card_exp_month, card_exp_year = user_card_params[:card_expiry].split(' / ')
    card_body = {
      card_number: user_card_params[:card_number],
      cvc: user_card_params[:cvc],
      card_type: user_card_params[:card_type],
      name_on_card: user_card_params[:name],
      card_exp_month: card_exp_month,
      card_exp_year: card_exp_year
    }

    card_management_service.create_card(body: card_body) do |success, failiure|
      success.call { current_user.reload }
      failiure.call { 'Card is not valid' }
    end
  end

  def service_error(error = nil)
    flash.now[:alert] = error.message
    render 'shared/flash_messages'
  end

  def checkout_error(error = nil)
    flash[:alert] = error.message
    render(js: "window.location = '#{checkout_index_path}'") && return
  end

  def verify_user_presence
    return if user_signed_in?

    redirect_to new_session_path(:user, checkout: true, from_curator: params[:from_curator]), alert: 'You need to sign in or sign up before continuing.'
  end

  def manage_quickbooks_account
    if current_user.qb_id.present?
      Quickbooks::CustomerService.new.update(user: current_user)
    else
      Quickbooks::CustomerService.new.create(user: current_user)
    end

    current_user.reload
  end

  def redirect_after_check?
    session[:from_curator].present? && current_user.active_member?
  end
end
