# frozen_string_literal: true

class User < ApplicationRecord
  blind_index :email, :username, expression: ->(v) { v.downcase }
  blind_index :first_name, :last_name, :phone, :company_name, :address_line1, :address_line2, :city, :state, :zip_code, :onelogin_id, :qb_id, :full_name, :extension, :curator_token, :country, :other_payment_method, :membership_site_password, :imported, :super_admin, :customer_id
  has_encrypted :email, :username, :first_name, :last_name, :phone, :company_name, :address_line1, :address_line2, :city, :state, :zip_code, :onelogin_id, :qb_id, :full_name, :extension, :curator_token, :country, type: :string
  has_encrypted :other_payment_method, :membership_site_password, :customer_id
  has_encrypted :imported, :super_admin, type: :boolean

  attr_accessor :login
  attr_accessor :from_checkout
  attr_accessor :from_curator
  attr_accessor :resetting_password
  attr_accessor :by_admin

  include ForgotPasswordConcern
  include UsInformationConcern

  EXTENSION_VALIDATOR = /\A[0-9]*\z/.freeze
  PHONE_VALIDATOR_REGEX = '((\(\d{3}\) ?)|(\d{3}-))?\d{3}-\d{4}'
  PASSWORD_MIN_LENGTH = 8
  DEFAULT_COUNTRY = 'United States (US)'
  CLIENT_ROLE = 'client'
  ZIP_CODE_VALIDATOR = /\A\d{5}(-\d{1,4})?\z/.freeze
  INVITATION_TYPES = { send_invitation: false, resend_invitation: true, confirm_invitation: :not_confirmed }.freeze

  extend FriendlyId
  friendly_id :username, use: %i[sequentially_slugged finders]

  enum role: { admin: 2, client: 0, manager: 1 }
  enum payment_method: { credit_card: 0, cash: 1, check: 2, other: 3 }

  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable, :confirmable

  has_many :line_items, dependent: :destroy
  has_one :user_card, dependent: :destroy
  has_one :billing_info, dependent: :destroy
  has_one :cart, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :order_history, class_name: 'Payment', dependent: :destroy
  has_many :user_product_versions, dependent: :destroy
  has_many :notes, as: :notable, dependent: :destroy
  has_many :activities, dependent: :destroy
  has_many :bulletins
  has_many :notifications, through: :bulletins, source: :user_notifiable, source_type: 'Notification'
  has_many :notification_emails, dependent: :destroy
  has_many :alert_users, dependent: :destroy
  has_many :alerts, through: :alert_users
  has_many :product_licenses, dependent: :destroy
  has_many :licensees, through: :user_product_versions, source: :product_license

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :phone, presence: true,
                    format: {
                      with: Regexp.new(PHONE_VALIDATOR_REGEX),
                      message: 'Invalid format'
                    }, on: :update, if: :not_recovering_password?
  validates :extension, length: { maximum: 4, message: 'is too long (maximum 4 digits are allowed)' },
                        format: {
                          with: Regexp.new(EXTENSION_VALIDATOR),
                          message: 'can only contain digits'
                        }, allow_blank: true
  validates :company_name, presence: true, on: :update, if: :not_recovering_password?
  validates :address_line1, presence: true, on: :update, if: :not_recovering_password?
  validates :city, presence: true,
                   format: {
                     with: CITY_VALIDATOR_REGEX,
                     message: 'can only contain letters'
                   }, on: :update, if: :not_recovering_password?
  validates :state, presence: true,
                    inclusion: {
                      in: proc { fetch_us_information('state_name') },
                      message: '%<value>s is not a valid state'
                    }, on: :update, if: :not_recovering_password?
  validates :zip_code, presence: true,
                       format: {
                         with: Regexp.new(ZIP_CODE_VALIDATOR),
                         message: 'Invalid format'
                       },
                       length: {
                         minimum: 5,
                         maximum: 10,
                         too_short: 'minimum 5 digits are rquired',
                         too_long: 'maximum 9 digits are allowed'
                       },
                       on: :update, if: :not_recovering_password?
  validates :username, presence: true, uniqueness: { case_sensitive: true },
                       on: :update, if: :not_recovering_password?
  validates :portal_policy, presence: true,
                            acceptance:
                              { accept: true, message: 'must be accepted to proceed.
                                Please contact Brentmark at info@brentmark.live if you have any questions. Thank you' },
                            if: :verify_portal_policy
  validates :password, password_complexity: true
  validates :payment_method, inclusion: { in: payment_methods.keys }

  after_initialize :set_defaults

  accepts_nested_attributes_for :notification_emails, reject_if: :all_blank, allow_destroy: true

  RoleType = Struct.new(:display_value, :actual_value)
  USER_ROLES ||= User.roles.collect { |key, _value| RoleType.new(key.humanize, key) }

  InvitationType = Struct.new(:display_value, :actual_value)

  PaymentMethodType = Struct.new(:display_value, :actual_value)
  USER_PAYMENT_METHODS ||= User.payment_methods.collect do |key, _value|
    PaymentMethodType.new(key.split('_').map(&:humanize).join(' '), key)
  end

  before_update :update_full_name, if: ->(user) { user.first_name_changed? || user.last_name_changed? }
  before_update :password_updated, if: ->(user) { user.encrypted_password_changed? }
  after_create :set_accepted_portal_policy_at_value, if: ->(user) { user.portal_policy? }

  scope :not_confirmed, -> { where(confirmed_at: nil) }

  def self.invitation_types
    INVITATION_TYPES.collect { |key, _value| InvitationType.new(key.to_s.titleize, _value) }
  end

  def self.search_fields
    %i[first_name last_name full_name phone company_name email customer_id]
  end

  def self.filter_fields
    %i[role email_sent]
  end

  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    login = conditions.delete(:login)
    where(conditions).find_by(username: login.strip.downcase) || where(conditions).find_by(email: login.strip.downcase)
  end

  def self.csv_export_fields
    %w[id full_name company_name email phone address_line1 address_line2 city
       state zip_code country role accepted_portal_policy_at]
  end

  def self.csv_display_header
    ['User ID', 'Name', 'Company Name', 'Email', 'Phone No', 'Address1', 'Address2',
     'City', 'State', 'Zip Code', 'Country', 'Role', 'Accepted Portal Policy At']
  end

  def self.associated_models
    %i[]
  end

  def administrative_right?
    super_admin? || admin?
  end

  def self.subscriptions(expiry_sign)
    scope = User.left_joins(user_product_versions: :product).where(products: { product_type: 0 })
    scope = scope.where("user_product_versions.expiry #{expiry_sign} ?", Time.current)
    scope = scope.where.not(onelogin_id:['', nil])
    scope = scope.group(:id)
  end

  def self.imported_non_invited_users(user_ids)
    User.where(id: user_ids, imported: true, email_sent: false, sign_in: false)
  end

  def self.imported_invited_users(user_ids)
    User.where(id: user_ids, imported: true, email_sent: true, sign_in: false)
  end

  def should_generate_new_friendly_id?
    slug.blank? || username_changed?
  end

  def send_invitation
    password = "#{SecureRandom.hex(User::PASSWORD_MIN_LENGTH / 2)}#"
    update_attribute(:password, password)
    update_attribute(:email_sent, true)
    RegistrationMailer.welcome(self, password, self).deliver_later
  end

  def fetch_order_history
    return order_history unless imported

    imported_date = Date.new(2020, 0o4, 28)
    order_history.where.not(created_at: imported_date.beginning_of_day..imported_date.end_of_day)
  end

  def notifications_count_label
    Bulletin.fetch_notifications(id).recently_added_notifications.count
  end

  def fetch_user_latest_notification
    fetch_user_notifications.limit(5)
  end

  def fetch_user_notifications
    Bulletin.fetch_notifications(id).includes(:user_notifiable).latest
  end

  def membership_recent_notifications
    recent_notification_ids = bulletins.recently_added_notifications.pluck(:user_notifiable_id)
    Notification.where(id: recent_notification_ids).membership_notifications
  end

  def self.alerts_for(product_ids)
    client_ids = []
    client_ids = client.joins(:user_product_versions).where(user_product_versions: { product_id: product_ids })
                       .where('expiry >= ? OR expiry IS NULL', current_time).pluck(:id)

    client_ids << client.joins(:product_licenses).where(product_licenses: { product_id: product_ids }).pluck(:id)
    client_ids = client_ids.flatten.uniq
  end

  def unacknowledged_alerts
    scope = Alert.active.joins(:alert_users)
    scope.where.not(publish_at: Time.zone.now..).or(scope.where(publish_at: nil))
    scope.where(alert_users: { user_id: id, status: AlertUser::STATUSES[:un_acknowledged] })
  end

  def has_unread_notifications
    bulletins.where(status: Bulletin::STATUSES[:un_acknowledged]).count.positive?
  end

  def product_licenses_for(product_id)
    user_product_versions.not_expired
                         .includes(product_license: :user)
                         .where(product_id: product_id)
  end

  def licensed_products
    product_licenses.joins(:user_product_version)
                    .where('expiry >= ?', Time.zone.now).where(user_product_versions: { status: 'active' })
                    .non_owner_licenses
                    .includes(:product)
  end

  def valid_credit_card?
    credit_card? && user_card.present? && user_card.not_expired?
  end

  def update_payment_method(method)
    self.payment_method = method
    save(validate: false)
  end

  def active_memberships
    scope = product_licenses.joins(:product, :user_product_version).where(products: { product_type: 'membership' })
    scope = scope.where(user_product_versions: { status: ['active', 'paid'], expiry: Time.zone.now.to_date..})
    scope.or(scope.where(user_product_versions: { renewal_reminder_notifier: true}))
  end

  def active_member?
    active_memberships.present?
  end

  def set_membership_site_password(password)
    self.membership_site_password = password

    self.save(validate: false)
  end

  def user_licensees_ids
    licensees.where.not(user_id: id).pluck(:user_id)
  end

  def secret_unsubscribe
    Digest::UUID.uuid_v3('UUID', "#{email}")
  end

  def unsubscribed_all?
    !(portal_marketing_email || portal_product_email || curator_marketing_email || curator_product_email)
  end

  private

  def verify_portal_policy
    return false if !client? || resetting_password.present? || by_admin.present?

    !email_sent || persisted?
  end

  def not_recovering_password?
    return false if resetting_password.present? || portal_policy.present?

    reset_password_token.blank?
  end

  def update_full_name
    self.full_name = "#{first_name} #{last_name}"
  end

  def password_updated
    self.updated_password = true
  end

  def set_accepted_portal_policy_at_value
    self.accepted_portal_policy_at = created_at
    save(validate: false)
  end

  def set_defaults
    if new_record?
      self.payment_method ||= :cash
      self.country ||= DEFAULT_COUNTRY
      self.super_admin ||= false
      self.imported ||= false
    end
  end

  def after_confirmation
    return unless qb_id.present?

    Quickbooks::CustomerService.new.update(user: self)
  end
end
