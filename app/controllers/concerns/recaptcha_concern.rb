# frozen_string_literal: true

module RecaptchaConcern
  extend ActiveSupport::Concern

  def valid_recaptcha(model: nil)
    @valid_recaptcha ||= verify_recaptcha(model: model)
  end
end
