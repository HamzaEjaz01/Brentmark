# frozen_string_literal: true

class TinymceMediaUploader < TinymceUploader

  def store_dir
    "#{Rails.env}/uploads/media"
  end

  def size_range
    1..100.megabytes
  end
end
