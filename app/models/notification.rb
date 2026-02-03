# frozen_string_literal: true

class Notification < ApplicationRecord
  blind_index :subject, :message
  has_encrypted :subject, type: :string
  has_encrypted :message

  PER_PAGE = 10

  attr_accessor :signature_type
  before_save :set_defaults

  extend FriendlyId
  friendly_id :subject, use: %i[sequentially_slugged finders]

  validates :subject, :message, presence: true
  validates_with NotificationsProductsValidator
  validates :publish_at_before_type_cast, coupon_date_time: true

#  enum notification_type: {
#   product: 0,
#   marketing: 1
# }
  enum notification_type: {
    product: 'product',
    marketing: 'marketing'
  }

  DisplayValues = Struct.new(:display_value, :actual_value)

  NOTIFICATION_TYPE_COLLECTION ||=
  notification_types.collect { |key, value| DisplayValues.new(key.titleize, key) }

  belongs_to :signature, optional: true
  has_many :notifiable_products, as: :notifiable, dependent: :destroy
  has_many :products, through: :notifiable_products

  scope :membership_notifications, -> { joins(:products).where(products: { product_type: :membership }) }

  def should_generate_new_friendly_id?
    slug.blank? || subject_changed?
  end

  def set_defaults
    self.notification_type ||= 'product' if new_record?
    self.products.delete_all if self.notify_all_users?
  end
end
