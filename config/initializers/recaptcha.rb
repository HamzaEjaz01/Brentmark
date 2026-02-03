# frozen_string_literal: true

Recaptcha.configure do |config|
  config.site_key = Rails.application.credentials.dig(Rails.env.to_sym, :google_recaptcha, :site_key)
  config.secret_key = Rails.application.credentials.dig(Rails.env.to_sym, :google_recaptcha, :secret_key)
end
