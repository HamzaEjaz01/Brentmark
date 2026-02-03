# frozen_string_literal: true

# frozen_string_literal: true

class ProductAttachmentValidator < ActiveModel::Validator
  def validate(record)
    return true unless record.publication?

    record.errors.add(:base, 'Publication Product must have at least one attachment') if record.product_attachment.blank?
    record.errors.add(:base, 'File size should be between 1 Byte and 100 Megabytes') unless record.product_attachment.present? && record.product_attachment.attachment&.size.in?(1.byte..100.megabytes)
  end
end
