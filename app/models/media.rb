# frozen_string_literal: true

class Media < ApplicationRecord
  mount_uploader :file, MediaUploader
  mount_uploader :file_2, MediaUploader

  enum media_type: { video: 0 }
  enum access_type: { premium: 0, free: 1 }

  MediaType = Struct.new(:display_value, :actual_value)
  AccessType = Struct.new(:display_value, :actual_value)

  MEDIA_TYPES ||= Media.media_types.collect { |key, _value| MediaType.new(key.titleize, key) }
  ACCESS_TYPES ||= Media.access_types.collect { |key, _value| AccessType.new(key.titleize, key) }

  validates :media_type, presence: true
  validates :access_type, presence: true

  belongs_to :product

  has_and_belongs_to_many :products, join_table: 'media_products'
  has_and_belongs_to_many :media_categories, join_table: 'media_media_categories'

  def self.filter_fields
    [
      { access_type: [] },
      { product_ids: [] },
      { media_category_ids: [] }
    ]
  end

  def self.bpanel_filter_fields
    %i[access_type product_ids media_category_ids]
  end
end
