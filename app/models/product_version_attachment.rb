# frozen_string_literal: true

class ProductVersionAttachment < ApplicationRecord
  belongs_to :product, optional: true
  belongs_to :product_version

  validates :attachment, presence: true

  mount_uploader :attachment, FileUploader

  after_create :set_product

  def file_name
    attachment.file.filename
  end

  def attachment_url
    attachment&.url
  end

  def name_with_extension
    "#{file_name}.#{attachment.file.extension}"
  end

  def file_extension
    attachment.file.extension
  end

  private

  def set_product
    update(product_id: product_version.product.id)
  end
end
