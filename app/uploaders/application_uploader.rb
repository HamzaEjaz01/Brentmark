# frozen_string_literal: true

class ApplicationUploader < CarrierWave::Uploader::Base
  storage :fog

  def store_dir
    "#{Rails.env}/uploads/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  def size_range
    1..1.megabytes
  end
end
