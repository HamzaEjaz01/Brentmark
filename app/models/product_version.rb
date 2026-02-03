# frozen_string_literal: true

class ProductVersion < ApplicationRecord
  belongs_to :product

  extend FriendlyId
  friendly_id :version, use: %i[sequentially_slugged finders]

  has_many :product_version_attachments, dependent: :destroy
  has_many :user_product_versions, dependent: :restrict_with_exception

  validates :version, presence: true

  accepts_nested_attributes_for :product_version_attachments,
                                allow_destroy: true,
                                reject_if: :file_missing?

  def fetch_attachments
    attachments_size = product_version_attachments.size
    return [product_version_attachments.first, 1] if attachments_size == 1

    attachments = {}
    product_version_attachments.order(created_at: :asc).each do |file|
      attachments[file.file_name] = file.attachment.read
    end

    [attachments, attachments.size]
  end

  def self.fetch_last_version_of_product(product_id)
    joins(:product).where(products: { id: product_id }).order(created_at: :desc).first
  end

  def self.export_csv_columns
    %w[name version]
  end

  def self.filter_fields
    %i[product_id]
  end


  def should_generate_new_friendly_id?
    slug.blank? || version_changed?
  end

  private

  def file_missing?(attributes)
    attributes['attachment'].blank? && attributes['attachment_cache'].blank?
  end
end
