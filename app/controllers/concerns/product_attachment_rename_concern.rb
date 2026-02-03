# frozen_string_literal: true

module ProductAttachmentRenameConcern
  extend ActiveSupport::Concern

  def product_attachment_name
    return [] if @product.blank?

    existing_attachment = @product.product_version_attachments.map(&:file_name)
    existing_attachment.collect { |file| file.slice(0, file.rindex('.')) }
  end

  def process_attachments
    return unless product_params[:product_type] == 'desktop_app'

    attachment_names = product_attachment_name

    params[:product][:product_versions_attributes].each do |version_key, _version_data|
      params[:product][:product_versions_attributes][version_key][:product_version_attachments_attributes].each do |version_attachment_key, _attachment_data|
        file = params[:product][:product_versions_attributes][version_key][:product_version_attachments_attributes][version_attachment_key][:attachment]
        next if file.blank?

        rename_file(file, attachment_names)
      end
    end
  end

  def attachment_name_and_extention(file)
    index = file.original_filename.rindex('.')
    file_name_without_extension = file.original_filename.slice(0, index)
    extention = file.original_filename.slice(index + 1, index + 3)

    [file_name_without_extension, extention]
  end

  def rename_file(file, attachment_names)
    file_name_without_extension, extention = attachment_name_and_extention(file)

    matching_cases = find_matching_names(attachment_names, file_name_without_extension)
    new_file_name = file_name_without_extension
    iteration = 1

    while matching_cases.positive?
      new_file_name = "#{file_name_without_extension}_#{iteration}"
      matching_cases = find_matching_names(attachment_names, new_file_name)
      iteration += 1
    end

    file.original_filename = "#{new_file_name}.#{extention}"
    attachment_names.push(new_file_name)
  end

  def find_matching_names(attachment_names, new_file_name)
    attachment_names.select { |name| name == new_file_name }.size
  end
end
