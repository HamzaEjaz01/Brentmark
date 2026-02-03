# frozen_string_literal: true

class RegistrationsController < Devise::RegistrationsController
  include CartConcern
  include RecaptchaConcern

  layout 'dashboard'

  before_action :set_resource, only: %i[edit update]
  before_action :set_card, only: %i[edit update]
  before_action :assign_user_attributes, only: %i[update]

  respond_to :html, :js

  def new
    super
  end

  def create
    build_resource(sign_up_params)
    if valid_recaptcha(model: resource) && resource.valid?
      resource.from_checkout = params[:user][:from_checkout].present?
      UserProfileService.new(user: resource, permitted_params: sign_up_params).register_user
      process_cart
    end

    respond_to { |format| format.js }
  end

  def edit
    super
  end

  def update
    Quickbooks::CustomerService.new.update(user: resource) if resource.qb_id.present?
    super
  end

  protected

  def update_resource(object, attributes)
    update_method = attributes[:password].present? ? :update_attributes : :update_without_password
    object.send(update_method, attributes)
  end

  def set_card
    @card = @resource.user_card || @resource.build_user_card
  end

  def set_resource
    @resource = resource
  end

  def assign_user_attributes
    current_user.assign_attributes(account_update_params.except(:password, :password_confirmation))
    return if account_update_params[:password].blank? || account_update_params[:password_confirmation].blank?

    current_user.assign_attributes(account_update_params)
  end

  def process_cart
    after_sign_up_cart_handler(resource, cookies[:cart])
    stored_location_for(resource)
    set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
  end

  def sign_in_after_change_password?
    true_user.client?
  end

  def set_flash_message_for_update(resource, prev_unconfirmed_email)
    return unless is_flashing_format?

    flash_key = if update_needs_confirmation?(resource, prev_unconfirmed_email)
                  :update_needs_confirmation
                else
                  :updated
                end
    set_flash_message :notice, flash_key
  end

  def set_resource_attributes
    resource.from_checkout = params[:user][:from_checkout].present?
    resource.from_curator = params[:user][:from_curator].present?
  end
end
