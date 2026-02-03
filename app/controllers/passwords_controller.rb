# frozen_string_literal: true

class PasswordsController < Devise::PasswordsController
  layout 'my_account'

  include RecaptchaConcern

  before_action :set_resource, only: %i[create update edit]
  before_action :verfiy_captcha, only: %i[create update]

  def new
    super
  end

  def create
    super
  end

  def edit
    super
  end

  def update
    self.resource = resource_class.reset_password_by_token(resource_params)
    yield resource if block_given?

    resource.resetting_password = true
    if resource.valid?
      resource.unlock_access! if unlockable?(resource)
      if Devise.sign_in_after_reset_password
        flash_message = resource.active_for_authentication? ? :updated : :updated_not_active
        set_flash_message!(:notice, flash_message)
        resource.after_database_authentication
        return sign_in_and_redirect(resource)
      else
        set_flash_message!(:notice, :updated_not_active)
      end
      respond_with resource, location: after_resetting_password_path_for(resource)
    else
      set_minimum_password_length
      respond_with resource
    end
  end

  private

  def generate_password_token
    return if resource_params[:reset_password_token].blank? && params[:reset_password_token].blank?

    original_token = resource_params[:reset_password_token] || params[:reset_password_token]
    Devise.token_generator.digest(self, :reset_password_token, original_token)
  end

  def set_resource
    login = resource_params[:login]&.strip&.downcase || ''

    self.resource = User.find_by(username: login) || User.find_by(email: login) || User.find_by(reset_password_token: generate_password_token)

    return if resource.present?

    render_edit
  end

  def verfiy_captcha
    return if valid_recaptcha(model: resource)

    return_to = params[:action] == 'create' ? :new : :edit
    render return_to
  end

  def render_edit
    token_message = set_token_message

    if resource_params[:login].present?
      redirect_back(fallback_location: root_path, alert: 'Invalid username or email given.')

    elsif params[:reset_password_token].present?
      flash[:alert] = token_message
      return

    elsif params[:user].present? && params[:user][:reset_password_token].present?
      redirect_back(fallback_location: root_path, alert: token_message)
    end
  end

  def after_sending_reset_password_instructions_path_for(resource_name)
    new_user_password_path if is_navigational_format?
  end

  def set_token_message
    user_agent = request.headers["User-Agent"]
    client = DeviceDetector.new(user_agent)
    @mobile_view = client.device_type == 'smartphone'

    token_message = if(@mobile_view)
                      "Your password token has expired.If you wish to change your
                       password again, please click on Lost your password."
                    else
                      "Your password token has expired.If you wish to change
                       your password again, please click on #{view_context.link_to 'Lost your password',
                       new_user_password_path, class: 'lost-passowrd', data: { turbolinks: false }}."
                    end
    token_message
  end
end
