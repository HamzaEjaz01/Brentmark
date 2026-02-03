# frozen_string_literal: true

class LicenseManagmentService < ApplicationService
  attr_reader :user_params, :user_product_version

  def initialize(user_product_version:, user_params: {})
    @user_params = user_params
    @user_product_version = user_product_version
  end

  def call(current_user)
    user = User.find_by(email: user_params[:email].strip)
    new_user = user.blank?

    ActiveRecord::Base.transaction do
      user = register_user if new_user
      return user unless user.persisted?

      product_license = create_license(user, current_user)
      update_email_attrs(new_user, product_license, user) if product_license.persisted?

      return product_license
    end
  end

  def create_product_owner_license
    product_id = user_product_version.product_id
    user_id = user_product_version.user_id

    product_license = ProductLicense.create(product_id: product_id,
                          user_id: user_product_version.user_id,
                          user_product_version_id: user_product_version.id,
                          owner_license: true)

    product_license
  end

  def assign_owner_license_on_cancel(status)
    return if status.blank?
    return if !status == 'cancelled' || !user_product_version.owner_license?

    UnassignExpireLicense.perform_async(user_product_version.id)
  end

  private

  def update_email_attrs(new_user, product_license, user)
    product_license.update(new_user: new_user, send_email: true, user_password: user.password)
  end

  def register_user
    permitted_params = user_params.merge(password: "#{SecureRandom.hex(User::PASSWORD_MIN_LENGTH / 2)}#")

    user = User.new(permitted_params)
    UserProfileService.new(user: user, permitted_params: permitted_params).update_user_attributes(true)
  end

  def create_license(user, current_user)
    permitted_params = { user_id: user.id, product_id: user_product_version.product.id,
                         user_product_version_id: user_product_version.id }
    permitted_params = permitted_params.merge!(owner_license: true) if current_user.id == user.id

    product_license = ProductLicense.create(permitted_params)
    product_license
  end
end
