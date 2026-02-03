# frozen_string_literal: true

DEFAULT_SORT_DIRECTION = 'desc'
SORT_ASC = 'asc'
SORT_DESC = 'desc'
CREDIT_CARD_TYPE_MAPPING = {
  'elo' => 'elo',
  'maestro' => 'maestro',
  'dankort' => 'dankort',
  'visa' => 'visa',
  'mastercard' => 'mastercard',
  'amex' => 'amex',
  'hipercard' => 'hipercard',
  'dinersclub' => 'diners',
  'discover' => 'discover',
  'unionpay' => 'unionpay',
  'jcb' => 'jcb',
  'laser' => 'laser',
  'visaelectron' => 'visaelectron'
}.freeze
WP_SITE_URL = Rails.application.credentials[Rails.env.to_sym][:site_url]
CONTACT_WP_SITE_URL = Rails.application.credentials[Rails.env.to_sym][:curator_wp_site_url]
MANDRIL_DEFAULT_FROM = "info@#{Rails.application.credentials[:mandril][:domain]}"
MANDRIL_USERNAME = Rails.application.credentials[:mandril][:username]
MANDRIL_PASSWORD = Rails.application.credentials[:mandril][:password]
NOTIFICATIONS_DELAY_SEC = 10_000
RECAPTCHA_MINIMUM_SCORE = 0.50
CITY_VALIDATOR_REGEX = /\A[^0-9]+\z/
ONELOGIN_PASSWORD = 'r4nchC0d312#'
SALE_EMAIL = 'sales@brentmark.com'
CURATOR_NOTIFICATION_EMAIL = 'notifications@brentmarkcurator.com'
ADMIN_NOTIFICATION_EMAILS = Rails.application.credentials[Rails.env.to_sym][:admin_notification_emails]
ADMIN_NAME = Rails.application.credentials[Rails.env.to_sym][:admin_name]
ADMIN_EMAIL = Rails.application.credentials[Rails.env.to_sym][:admin_email]
QUICKBOOKS_EXPIRATION_EMAILS = Rails.application.credentials[Rails.env.to_sym][:quickbooks_expiration_emails]
MEMBERSHIP_SITE_URL = Rails.application.credentials.dig(Rails.env.to_sym, :membership, :site_url)
MEMBERSHIP_BASIC_AUTH_USERNAME = Rails.application.credentials.dig(Rails.env.to_sym, :membership, :basic_auth_username)
MEMBERSHIP_BASIC_AUTH_PASSWORD = Rails.application.credentials.dig(Rails.env.to_sym, :membership, :basic_auth_password)
