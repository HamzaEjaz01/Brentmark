# frozen_string_literal: true

class VimeoUploaderService
  def initialize(product)
    @product = product
    @media = product.media
  end

  def upload_all
    upload(:file, :vimeo_file_id)
    upload(:file_2, :vimeo_file_2_id)
  end

  private

  def upload(param_key, column_key)
    media_file = @media.send(param_key)

    return unless media_file.present? && media_file.cached?
    return unless File.exist?(media_file.path)

    # Delete existing video from Vimeo if any
    if (existing_id = @media.send(column_key)).present?
      DeleteVimeoVideosJob.perform_later([existing_id])
    end

    # Upload to Vimeo
    vimeo_id = VimeoService.new(media_file.path).upload(title: @product.title)
    @media.update_column(column_key, vimeo_id) if vimeo_id.present?
  ensure
    if media_file&.path
      parent_dir = File.dirname(media_file.path)
      FileUtils.rm_rf(parent_dir) if File.directory?(parent_dir)
    end
  end
end
