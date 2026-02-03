# frozen_string_literal: true

class ImageUploader < ApplicationUploader
  include CarrierWave::MiniMagick

  version :medium do
    process resize_to_fill: [253, 317]
  end

  version :thumb do
    process resize_to_fill: [66, 66]
  end

  def size_range
    1..2.megabytes
  end

  def content_type_whitelist
    %w[jpg jpeg gif png]
  end
end
