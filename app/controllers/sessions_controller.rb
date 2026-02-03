# frozen_string_literal: true

class SessionsController < Devise::SessionsController
  include RecaptchaConcern
  include UserImpersonateConcern
  include MembershipConcern

  prepend_before_action :validate_captcha, only: %i[create]

  layout 'my_account'

  def new
    message = '<span><span class="disclaimer"><strong>Please Note: The Brentmark Portal currently supports a variety of modern browsers:</strong></span><br>
               <span>Microsoft Edge, Mozilla Firefox 29+, Chrome 34+, Safari and other modern browsers compatible with HTML5 and CSS3.</span></span>'

    flash.now[:notice] = message
    super
  end

  def create
    super
  end

  def destroy
    reload_cart!
    membership_managment_service.logout
    super
    stop_impersonating_user
    reset_session
  end

  def curator_sign_out
    sign_out(current_user) if params["from_curator"] == "true" && current_user.present?
    redirect_to MEMBERSHIP_SITE_URL
  end

  private

  def validate_captcha
    return if valid_recaptcha(model: resource)

    self.resource = resource_class.new sign_in_params
    respond_with_navigational(resource) { render :new }
  end
end
