# frozen_string_literal: true

class ProductAttachment < ApplicationRecord
  belongs_to :product

  validates :attachment, presence: true

  mount_uploader :attachment, FileUploader

  def file_name
    attachment.file.filename
  end

  def attachment_url
    attachment&.url
  end

  def name_with_extension
    "#{file_name}.#{attachment.file.extension}"
  end
end
