# frozen_string_literal: true

ONELOGIN_CLIENT_ID ||= Rails.application.credentials[Rails.env.to_sym][:onelogin][:client_id]
ONELOGIN_CLIENT_SECRET ||= Rails.application.credentials[Rails.env.to_sym][:onelogin][:client_secret]
ONELOGIN_SUBDOMAIN ||= Rails.application.credentials[Rails.env.to_sym][:onelogin][:subdomain]
ONELOGIN_REDIRECT_BASE_URL ||= Rails.application.credentials[Rails.env.to_sym][:onelogin][:redirect_base_url]
