# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include ExceptionHandler
  include SortConcern
  include CartConcern
  include MembershipConcern

  impersonates :user

  protect_from_forgery unless: -> { wordpress_signin? }

  before_action :store_user_location!, if: :storable_location?
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :prepare_exception_notifier

  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActionController::InvalidCrossOriginRequest, with: :render_400_js
  rescue_from StandardError, with: :runtime_error if Rails.env.production?

  include ApplicationHelper

  def after_sign_in_path_for(resource)
    return reset_password_profile_path(user_id: resource.id) if show_reset_password_screen?(resource)
    return portal_policy_path(new_user: 'false') if show_portal_policy(resource)

    resource.update_attribute(:sign_in, true)
    if resource.admin? || resource.manager?
      if stored_location_for(resource) == bpanel_quickbooks_connect_path
        return bpanel_quickbooks_connect_path
      else
        return bpanel_root_path
      end
    end

    after_sign_up_cart_handler(current_user, cookies[:cart])
    after_login_path_handler
  end

  protected

  def storable_location?
    request.get? && is_navigational_format? && !devise_controller? && !request.xhr?
  end

  def store_user_location!
    store_location_for(:user, request.fullpath)
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(
      :account_update,
      keys:
        [:first_name, :last_name, :phone, :company_name, :address_line1,
         :address_line2, :city, :state, :zip_code, :username, :country, :email, :payment_method,
         :other_payment_method, :extension, :by_admin, notification_emails_attributes: %i[id email_address _destroy]]
    )

    devise_parameter_sanitizer.permit(:sign_in, keys: %i[login password])
    devise_parameter_sanitizer.permit(
      :sign_up, keys: %i[email first_name last_name portal_policy from_curator password password_confirmation updated_password]
    )
  end

  def not_found(error = nil)
    error = 'Not found.' if error.blank?
    return redirect_to(root_path, alert: error)
  end

  def wordpress_signin?
    params[:wp].present?
  end

  def prepare_exception_notifier
    user = true_user == current_user ? current_user : true_user
    request.env['rollbar.exception_data'] = {
      current_user: user
    }
  end

  def show_reset_password_screen?(resource)
    resource.update_attribute(:sign_in, true)

    ((resource.imported? || resource.email_sent?) && !resource.sign_in? && !resource.updated_password) ||
      resource.email_sent? && !resource.updated_password
  end

  def show_portal_policy(resource)
    resource.client? && !resource.portal_policy? && true_user.client?
  end

  def accepted_portal_policy
    return redirect_to portal_policy_path(new_user: 'false') if show_portal_policy(current_user)
  end

  def render_400_js
    self.response_body = nil

    return head :bad_request
  end

  def runtime_error(exception = nil)
    if exception.blank?
      exception = NoMethodError.new(['An error occurred while accessing: ', request.original_url].join)
    end
    Rollbar.error(exception, env: request.env)

    logger.tagged('RUNTIME_ERROR') { logger.debug(exception.inspect) }
    flash[:alert] = t('general_error', contact_us: (helpers.link_to 'contact us', "#{WP_SITE_URL}contact")).html_safe

    respond_to do |format|
      format.html { redirect_to(request.referer || root_path) }
      format.js { render js: 'window.top.location.reload(true);' }
      format.any { head :not_found }
    end
  end
end
