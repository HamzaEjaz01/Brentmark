# frozen_string_literal: true

class ProductVersionValidator < ActiveModel::Validator
  def validate(record)
    return true unless record.desktop_app?

    product_versions_count = record.product_versions.size
    mark_for_destruction_versions = record.product_versions.select(&:_destroy).size
    if product_versions_count == mark_for_destruction_versions
      record.errors.add(:base, 'Desktop Porduct must have at least one version')
    end
    record.product_versions.each do |product_version|
      attachments_mark_for_destruction = product_version.product_version_attachments.select(&:_destroy).size
      attachments_size = product_version.product_version_attachments.size
      if attachments_size == attachments_mark_for_destruction && !product_version._destroy
        return record.errors.add(:base, 'Product Version must have at least one attachment')
      end
      product_version.product_version_attachments.each do |attachment|
        return record.errors.add(:base, 'File size should be between 1 Byte and 100 Megabytes') unless (attachment.attachment.size).in?(1.byte..100.megabytes)
      end
    end
  end
end
