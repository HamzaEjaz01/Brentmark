# frozen_string_literal: true

class ProductLicense < ApplicationRecord
  attr_accessor :new_user, :send_email, :user_password

  belongs_to :user
  belongs_to :product
  belongs_to :user_product_version

  validates :product_id, uniqueness: { scope: :user_id, message: 'is already assigned to this user' }

  scope :non_owner_licenses, -> { where(owner_license: false) }
  after_create_commit :send_notification_email

  private

  def send_notification_email
    return unless send_email

    if new_user
      return ProductLicenseMailer.notify_new_licensee(id, user_id, user_password).deliver_later
    end

    ProductLicenseMailer.notify_existing_licensee(id).deliver_later
  end
end
