# frozen_string_literal: true

class TinymceUploader < CarrierWave::Uploader::Base
  storage :fog

  def store_dir
    "#{Rails.env}/uploads/"
  end

  def initialize(*)
    super

    self.fog_directory = Rails.application.credentials.dig(Rails.env.to_sym, :aws, :tinymce_images_bucket_name)
    self.fog_public = true
  end

  def size_range
    1..1.megabytes
  end
end
