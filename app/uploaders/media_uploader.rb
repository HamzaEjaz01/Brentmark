# frozen_string_literal: true

class MediaUploader < ApplicationUploader
  storage :file # This avoids S3 entirely

  def store_dir
    "uploads/tmp/#{model.class.to_s.underscore}/#{mounted_as}/#{model.id}"
  end

  # Skip storing to permanent storage on local or S3
  def store!(*_args)
    cached! unless cached?
  end

  def extension_whitelist
    %w[mp4 mov avi mkv webm m4v wmv]
  end

  def content_type_whitelist
    ['video/mp4', 'video/quicktime', 'video/x-msvideo', 'video/x-matroska', 'video/webm', 'video/x-m4v',
     'video/x-ms-wmv']
  end

  def size_range
    0.megabyte..2.gigabytes
  end
end
