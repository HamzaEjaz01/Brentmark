# frozen_string_literal: true

module ImageUploadConcern
  extend ActiveSupport::Concern
  include ProductAttachmentRenameConcern

  def upload_to_s3(file, type)
    generate_unique_filename(file)

    uploader = type == 'media' ? TinymceMediaUploader.new : TinymceUploader.new
    uploader.store!(file)

    uploader.url
  end

  def generate_unique_filename(file)
    filename, extension = attachment_name_and_extention(file)

    file.original_filename = [filename, Time.zone.now].join('_')
    file.original_filename = [file.original_filename, extension].join('.')
  end
end
