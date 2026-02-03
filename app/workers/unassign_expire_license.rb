# frozen_string_literal: true

class UnassignExpireLicense
  include Sidekiq::Worker

  def perform(user_product_version_id, delete_user_product_version = false)
    user_product_version = UserProductVersion.find_by(id: user_product_version_id)
    return if user_product_version.blank?

    user = user_product_version.user
    product_id = user_product_version.product_id

    ActiveRecord::Base.transaction do
      assign_license(user, product_id, user_product_version)
      user_product_version.destroy if delete_user_product_version
    end
  end

  def delete_license(user_product_version)
    user_product_version.product_license&.destroy
  end

  def assign_license(user, product_id, user_product_version)
    active_product_version_ids = user.product_licenses_for(product_id).pluck(:id)
    first_unassigned_liecense = UserProductVersion.where(id: active_product_version_ids)
                                                  .select { |sub| sub.product_license.blank? }.first
    return if first_unassigned_liecense.blank?

    delete_license(user_product_version)
    license_management_service(first_unassigned_liecense).create_product_owner_license
  end

  def license_management_service(user_product_version)
    @license_management_service ||= LicenseManagmentService.new(user_product_version: user_product_version)
  end
end
