# frozen_string_literal: true

class Product < ApplicationRecord
  attr_accessor :quantity

  PER_PAGE_ON_SHOP = 12
  DISCOUNT_PERCENT_FOR_SECOND_PURCHASE = 50

  include ProductPriceSettersConcern

  extend FriendlyId
  friendly_id :title, use: %i[sequentially_slugged finders]

  mount_uploader :image, ImageUploader

  enum status: { draft: 0, publish_pending: 1, publish: 2, customized: 3 }
  enum product_type: { web_app: 0, desktop_app: 1, publication: 2, membership: 3, media: 4 }

  ProductStatus = Struct.new(:display_value, :actual_value)
  ProductType = Struct.new(:display_value, :actual_value)

  PRODUCT_STATUSES ||= Product.statuses.collect { |key, _value| ProductStatus.new(key.titleize, key) }
  MEDIA_STATUSES ||= Product.statuses.slice('draft', 'publish').map { |key, _| ProductStatus.new(key.titleize, key) }
  PRODUCT_TYPES ||= Product.product_types.reject { |key, _| key == "media" }.collect { |key, _value| ProductType.new(key.titleize, key) }

  scope :active, -> { where(is_active: true) }
  scope :shop_products, -> { where(status: %i[publish customized]).active }
  scope :membership_products, -> { membership.active.publish }
  scope :media_associated_products, -> { not_media.not_publication.publish.active }

  validates :title, length: { maximum: 255 }, uniqueness: { case_sensitive: false }
  validates :renewal_price, presence: true, inclusion: { in: 0..999_999, message: 'is not in valid range' }
  validates :product_type, presence: true, inclusion: { in: Product.product_types.keys }
  validates :status, presence: true, inclusion: { in: Product.statuses.keys }
  validates :link, presence: true, strict_url: true, if: ->(product) { product.web_app? }
  validates :discount_price, discount_price: true
  validates :sales_price, inclusion: { in: 0..999_999, message: 'is not in valid range' },
                          sales_price: true, allow_blank: true
  validates :sale_end_date, sale_end_date: true
  validates :discount_price_quantity, inclusion: { in: 0..999_999, message: 'is not in valid range' },
                                      allow_blank: true
  validates :on_boarding_price, inclusion: { in: 0..999_999, message: 'is not in valid range' },
                                on_boarding_price: true, unless: :media?
  validates :acronym, presence: true, uniqueness: { case_sensitive: false },
                      length: {
                        maximum: 8,
                        message: 'is too long (maximum 8 characters are allowed)'
                      }
  validates :on_boarding_expiry, :renewal_expiry, inclusion: { in: 1..365, message: 'is not in valid range' },
                                                  product_expiry: true, unless: ->( product ) { product.publication? || product.media? }
  validates :category, presence: true, unless: :media?

  validates_with ProductVersionValidator
  validates_with ProductAttachmentValidator

  has_one :product_attachment, dependent: :destroy
  has_one :media, dependent: :destroy

  has_many :line_items, dependent: :destroy
  has_many :product_versions, dependent: :destroy
  has_many :product_version_attachments, dependent: :destroy
  has_many :coupon_code_products, dependent: :destroy
  has_many :coupon_codes, through: :coupon_code_products
  has_many :activities, as: :loggable, dependent: :destroy
  has_many :notifiable_products
  has_many :notifications, through: :notifiable_products, source: :notifiable, source_type: 'Notification'
  has_many :alerts, through: :notifiable_products, source: :notifiable, source_type: 'Alert'
  has_many :user_product_versions, dependent: :destroy
  has_many :content_types, dependent: :destroy
  has_many :product_licenses, dependent: :destroy

  has_and_belongs_to_many :associated_media, class_name: 'Media', join_table: 'media_products'

  belongs_to :category, optional: true

  after_save :set_published_at
  after_initialize :set_defaults

  accepts_nested_attributes_for :product_versions, reject_if: :all_blank, allow_destroy: true
  accepts_nested_attributes_for :product_attachment, reject_if: :all_blank, allow_destroy: true
  accepts_nested_attributes_for :content_types, reject_if: :all_blank, allow_destroy: true
  accepts_nested_attributes_for :media, reject_if: :all_blank, allow_destroy: true

  delegate :access_type, to: :media, allow_nil: true
  delegate :product_ids, to: :media, allow_nil: true
  delegate :media_category_ids, to: :media, allow_nil: true

  def related_category_products
    category_id.present? ? Product.active.publish.where.not(id: id).where(category_id: category_id) : Product.none
  end

  def image_url(version: :medium)
    { medium: image.medium.url, thumb: image.thumb.url }[version]
  end

  def self.with_category(category_id = nil)
    category_id.present? ? where(category_id: category_id) : all
  end

  def self.search_fields
    %i[title]
  end

  def self.filter_fields
    %i[category_id status]
  end

  def fetch_latest_version
    return unless desktop_app?

    product_versions.last
  end

  def fetch_link_host
    uri = URI.parse(link)

    uri.host
  end

  def on_sale?
    return sales_price.present? if sale_start_date.blank? && sale_end_date.blank?

    sale = false
    sale = sale_start_date <= Date.current if sale_start_date.present?
    sale && sale_end_date >= Date.current if sale_end_date.present?
  end

  def price
    return sales_price if on_sale?
    return on_boarding_price if !publication? && !media?

    renewal_price
  end

  def discounted_price
    return price if discount_price.blank?

    price - discount_price
  end

  def sale_start_date
    self[:sale_start_date]&.to_date
  end

  def sale_end_date
    self[:sale_end_date]&.to_date
  end

  def self.associated_models
    %i[category media]
  end

  def self.csv_export_fields
    if first&.media?
      %w[title renewal_price media.media_categories.name media.products.title status media.media_type media.access_type media.bundled is_active]
    else
      %w[title renewal_price category.name status product_type is_active]
    end
  end

  def self.csv_display_header
    if first&.media?
      ['Title', 'Original Price($)', 'Media Categories', 'Associated Products', 'Status', 'Media Type', 'Access Type', 'Bundled Video', 'Active/Inactive']
    else
      ['Title', 'Original Price($)', 'Category', 'Status', 'Product Type', 'Active/Inactive']
    end
  end

  def self.versioned_products
    joins(:product_versions).distinct.latest(column: :title, sort: :asc)
  end

  def self.payment_wise_products(payment)
    products = Product.includes(:line_items).where(line_items: {cart_id: payment.cart_id, payment_id: payment.id})

    products.each do |product|
      line_item = product.line_items.first

      next unless line_item
      product.quantity = line_item.quantity
    end
  end

  def should_generate_new_friendly_id?
    slug.blank? || title_changed?
  end

  def self.for_user_alert(user_id, product_ids)
    product_titles =
      joins(:user_product_versions)
      .where(user_product_versions: { user_id: user_id, product_id: product_ids }).pluck(:title)

    product_titles <<
      joins(:product_licenses)
      .where(product_licenses: { user_id: user_id, product_id: product_ids }).pluck(:title)

    product_titles = product_titles.flatten.uniq
  end

  def ordered_content_types
    content_types.latest(column: :position, sort: :asc)
  end

  def monthly_membership?(purchase_price)
    purchase_price == one_month_price
  end

  private

  def set_published_at
    saved_change_to_status? && publish? && update(published_at: Time.zone.now)
  end

  def set_defaults
    # self.is_active ||= true if new_record?
    self.link ||= self.link.to_s.gsub(' ', '')
  end
end
