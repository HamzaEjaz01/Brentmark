# frozen_string_literal: true

class Alert < ApplicationRecord
  STATUSES = {
    active: 'active',
    disabled: 'disabled'
  }.freeze

  enum status: STATUSES

  validates :message, :title, presence: true
  validates :publish_at_before_type_cast, coupon_date_time: true
  validates_with AlertsProductsValidator

  has_many :notifiable_products, as: :notifiable, dependent: :destroy
  has_many :products, through: :notifiable_products
  has_many :alert_users, dependent: :destroy
  has_many :users, through: :alert_users

  def self.for_users(params)
    return User.client if params[:general].to_i.positive?

    User.alerts_for(params[:product_ids])
  end

  def acknowledgeable?(user)
    user.user_product_versions.where(product_id: product_ids).all?(&:close_alert?)
  end

  def self.for_products(user_id, alert_ids)
    joins(:alert_users).where(alert_users: { user_id: user_id, alert_id: alert_ids })
  end

  def generate_for_users
    alert_users.destroy_all
    return generate_for_all_users if general?

    generate_for_selected_products
  end

  def generate_for_all_users
    generate_alerts(User)
  end

  def generate_for_selected_products
    user_ids = User.alerts_for(product_ids)
    generate_alerts(User.where(id: user_ids))
  end

  def generate_alerts(scope)
    alerts = []

    scope.find_each do |user|
      alerts.push(alert_id: id, user_id: user.id, created_at: current_time, updated_at: current_time)
    end

    return true if alerts.length.zero?
    AlertUser.insert_all(alerts)
  end

  def current_time
    Time.zone.now
  end

  def to_be_published?
    publish_at.present? && publish_at > current_time
  end
end
