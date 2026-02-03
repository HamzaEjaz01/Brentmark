# frozen_string_literal: true

class MediaCategory < ApplicationRecord
  include BaseCategory

  has_and_belongs_to_many :media, class_name: 'Media', join_table: 'media_media_categories'

  def products
    media.includes(:product).map(&:product).compact.uniq
  end
end
