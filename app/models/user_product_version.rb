# frozen_string_literal: true

class UserProductVersion < ApplicationRecord
  has_paper_trail(
    only: %i[product_version_id is_installed],
    meta: {
      product_version_name: proc do |user_product_version|
        user_product_version.product_version.name if user_product_version.product.desktop_app?
      end,
      product_version_number: proc do |user_product_version|
        user_product_version.product_version.version if user_product_version.product.desktop_app?
      end
    },
    on: %i[create update]
  )

  blind_index :license
  has_encrypted :license, type: :string

  enum status: { active: 0, cancelled: 1 }
  enum payment_status: { paid: 0, pending: 1, free: 2 }

  delegate :manual?, to: :payment
  delegate :automated?, to: :payment

  belongs_to :user
  belongs_to :product
  belongs_to :payment
  belongs_to :line_item
  belongs_to :product_version, optional: true

  has_many :notes, as: :notable, dependent: :destroy

  has_one :product_license, dependent: :destroy

  scope :client_only, -> { joins(:user).where(users: { role: 'client' }) }
  scope :not_expired, -> { where('expiry >= ?', current_time).or(where('expiry is NULL')) }
  scope :expired, -> { where('expiry < ?', current_time) }
  scope :expired_on, -> (date) { where(expiry: date.beginning_of_day..date.end_of_day) }
  scope :within_thirty_days_expiry, -> { where(expiry: (current_time + 3.days)..current_time + 30.days) }
  scope :within_three_days_expiry, -> { where(expiry: current_time..current_time + 3.days) }
  scope :manual_payments, -> { joins(:user).where.not(users: { payment_method: 'credit_card' }) }
  scope :automated_payments, -> { joins(:user).where(users: { payment_method: 'credit_card' }) }
  scope :monthly_subscriptions, -> { where(monthly_subs: true) }
  scope :yearly_subscriptions, -> { where(monthly_subs: false) }

  validates_with DateTimeValidator

  validates :status, inclusion: { in: statuses.keys }

  STATUS_FILTERS = {
    'Status' => %w[active cancelled expired 3_days_expiry 30_days_expiry],
    'Payment Status' => %w[free paid pending],
    'Payment Type' => %w[automated manual],
  }.freeze

  def latest_version?
    product.fetch_latest_version&.id == product_version_id
  end

  def owner?(onsite_user)
    user == onsite_user
  end

  def expired?
    return false if expiry.blank?

    expiry < Time.zone.now
  end

  def owner_license?
    product_license&.owner_license?
  end

  def update_product_version(product, user, product_version_id)
    update(product_version_id: product_version_id, is_installed: true, show_install_update: false)
    AlertService.new(user).acknowledge_subscription(product)
  end

  def self.associated_models
    %i[user product product_version payment]
  end

  def self.csv_export_fields
    %w[user.customer_id user.full_name user.company_name user.email user.phone user.address_line1 user.address_line2 user.city user.state user.zip_code user.country product.title product.product_type license product_version.name product_version.version expiry status payment_status user.payment_method user.portal_marketing_email user.portal_product_email user.curator_marketing_email user.curator_product_email]
  end

  def self.csv_display_header
    ['Customer ID', 'Name', 'Company Name', 'Email', 'Phone No', 'Address1', 'Address2', 'City', 'State',
     'Zip Code', 'Country', 'Product Name', 'Product Type', 'License', 'Version Name', 'Version Number',
     'Download Dates', 'Expiry', 'Status', 'Payment Status', 'Payment Preference', 'Payment Type', 'Brentmark Marketing Emails', 'Brentmark Product Emails', 'Curator Marketing Emails', 'Curator Product Emails']
  end

  def self.fetch_user_purchases(user)
    user = User.find(user) if user.class == Integer
    user_product_versions =
      active
      .includes(:user, :product_license, product: :product_versions)
      .joins(:product).where.not(products: { product_type: :membership })
      .where(users: { id: user.id })

      return user_product_versions.not_expired if user.credit_card?
      user_product_versions
  end

  def self.memberships_for(user)
    active
    .includes(:user, :product_license)
    .joins(:product).where(products: { product_type: :membership })
    .where(users: { id: user.id })
  end

  def self.filter_fields
    %i[product_id]
  end

  def self.filter_by_month(query)
    date = DateTime.parse(query)

    where(expiry: date...date.next_month)
  end

  def self.fetch_entries(expiry_date_range, auto_renew: nil)
    results =
      joins(:user).where(users: { payment_method: 'credit_card', auto_billing: true })
      .includes({ user: :user_card }, :line_item, product: :product_versions)
      .active
      .where(expiry: expiry_date_range)

    return results if auto_renew.nil?

    results.where(autorenew: auto_renew)
  end

  def self.associated_models_search
    %i[user]
  end

  def self.filter_by_status(status)
    case status
    when 'active' then active.not_expired
    when 'expired' then expired
    when '30_days_expiry' then within_thirty_days_expiry
    when '3_days_expiry' then within_three_days_expiry
    when 'cancelled' then cancelled
    when 'pending' then pending
    when 'paid' then paid
    when 'manual' then manual_payments
    when 'automated' then automated_payments
    when 'free' then free
    end
  end

  def self.filter_by_subscription_expiry(days)
    select{ |item| (((Time.zone.now - item.expiry)/86400).to_i) == days }
  end

  def self.fetch_records(expiry, product_id, user_id)
    where(expiry: expiry, product_id: product_id, user_id: user_id)
  end

  def close_alert?
    product.web_app? || latest_version?
  end

  def self.with_card(card_type)
    year = Time.zone.now.year
    month = Time.zone.now.month
    if card_type.to_sym == :valid
      scope = joins(user: :user_card)
      scope = scope.where(users: { user_cards: { card_exp_year: year+1.. }}).or(scope.where(users: { user_cards: { card_exp_year: year, card_exp_month: month..}}))
    else
      scope = joins(user: :user_card)
      scope = scope.where.not(users: { user_cards: { card_exp_year: year+1..}})
      scope = scope.where.not(users: { user_cards: {card_exp_year: year, card_exp_month: month..}})
    end
  end

  def licensee_email
    product_license&.user&.email
  end
end
