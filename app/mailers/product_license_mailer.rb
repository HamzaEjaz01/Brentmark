# frozen_string_literal: true

class ProductLicenseMailer < ApplicationMailer
  add_template_helper(ProductHelper)

  def notify_new_licensee(product_license_id, user_id, password)
    @user = find_user(user_id)
    @license = find_product_license(product_license_id)
    return if @license.blank? || @user.blank?

    @password = password

    mail to: @user.email, subject: build_subject('Welcome to Brentmark!')
  end

  def notify_existing_licensee(product_license_id)
    @license = find_product_license(product_license_id)
    @user = @license.user

    mail to: @user.email, subject: build_subject('Brentmark has Assigned you a Product License')
  end

  private

  def find_user(user_id)
    User.find_by(id: user_id)
  end

  def find_product_license(product_license_id)
    ProductLicense.find_by(id: product_license_id)
  end
end
