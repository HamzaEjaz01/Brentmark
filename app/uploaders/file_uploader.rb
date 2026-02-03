# frozen_string_literal: true

class FileUploader < ApplicationUploader
  def size_range
    1..100.megabytes
  end

  def content_type_whitelist
    %w[pdf zip exe octet-stream x-msdownload x-exe dos-exe x-winexe msdos-windows x-msdos-program]
  end
end
