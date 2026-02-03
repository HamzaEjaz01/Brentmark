# frozen_string_literal: true

OAUTH_CONSUMER_KEY ||= Rails.application.credentials.dig(Rails.env.to_sym, :quickbooks, :consumer_key)
OAUTH_CONSUMER_SECRET ||= Rails.application.credentials.dig(Rails.env.to_sym, :quickbooks, :consumer_secret)
QUICKBOOKS_REALM_ID ||= Rails.application.credentials.dig(Rails.env.to_sym, :quickbooks, :realm_id)
PAYMENT_WEBHOOK_VERIFICATION_TOKEN ||= Rails.application.credentials.dig(Rails.env.to_sym, :quickbooks, :payment_webhook_verification_token)

oauth_params = {
  site: 'https://appcenter.intuit.com/connect/oauth2',
  authorize_url: 'https://appcenter.intuit.com/connect/oauth2',
  token_url: 'https://oauth.platform.intuit.com/oauth2/v1/tokens/bearer'
}

::QB_OAUTH2_CONSUMER = OAuth2::Client.new(OAUTH_CONSUMER_KEY, OAUTH_CONSUMER_SECRET, oauth_params)

Quickbooks.sandbox_mode = !Rails.env.production?
