# frozen_string_literal: true

class OneloginManagementService < ApplicationService
  attr_reader :body

  def initialize(body: {})
    @body = body
  end

  def sign_up(password:)
    created_user = onelogin_sso_service.register_user(params: onelogin_create_params(body))
    return created_user unless created_user.valid?

    set_password(user_id: created_user.data.id, password: password)

    created_user
  end

  def sign_up_with_login(password:)
    sign_up(password: password)

    sign_in(email: body[:email], password: password)
  end

  def set_password(user_id:, password:)
    return if password.blank?

    onelogin_sso_service.assign_password(user_id: user_id, password: password)
  end

  def sign_in(email:, password:)
    onelogin_sso_service.generate_session_token(email: email, password: password)
  end

  def sign_out(user_id:)
    onelogin_sso_service.log_out(user_id: user_id)
  end

  def update_user(user_id:)
    onelogin_sso_service.account_update(user_id, onelogin_update_params(body))
  end

  def update_profile(user:)
    set_password(user_id: user.onelogin_id, password: body[:password])
    update_user(user_id: user.onelogin_id)
  end

  def delete_user(user_id:)
    onelogin_sso_service.destroy_user(user_id: user_id)
  end

  def assign_role_to_user(user_id:, link_host:)
    role_response = onelogin_sso_service.find_role(link_host: link_host)
    return role_response unless role_response.valid?

    user_has_role = onelogin_sso_service.user_has_role?(user_id: user_id, role_id: role_response.data.id)
    return user_has_role unless user_has_role.valid?

    return if user_has_role.data[:has_role].present?

    onelogin_sso_service.assign_role(user_id: user_id, role_id: role_response.data.id)
  end

  def update_user_email(email:, user_id:)
    onelogin_sso_service.update_email(email: email, user_id: user_id)
  end

  def exists?(email:)
    response = onelogin_sso_service.find_user(params: { email: email })
    return false unless response.valid?

    response.data.count.positive?
  end

  def launch_app(user:, password:, product:, request:)
    delete_from_onelogin(user)
    return @delete_user_response if @delete_user_response.present? && !@delete_user_response.valid?

    create_activity(user, request, product)
    if !exists?(email: user.email)
      response = sign_up(password: ONELOGIN_PASSWORD)
      return response unless response.valid?

      user.update(onelogin_id: response.data.id.to_s)

      response = assign_role_to_user(user_id: user.onelogin_id, link_host: product.fetch_link_host)
      return response if response.present? && !response.valid?
    end

    sign_in(email: user.email, password: password)
  end

  def disable_user(user:, message:)
    return unless %w[pending cancel].include?(message)

    user_purchases =
      UserProductVersion.paid.fetch_user_purchases(user.id).where(products: { product_type: 'web_app' })
    return if user_purchases.count.positive?

    response = delete_user(user_id: user.onelogin_id)
    user.update(onelogin_id: nil) if response.valid?
  end

  private

  def onelogin_sso_service
    @onelogin_sso_service ||= Onelogin::SsoService.new
  end

  def onelogin_create_params(body)
    { firstname: body[:first_name], lastname: body[:last_name], email: body[:email] }
  end

  def onelogin_update_params(body)
    {
      firstname: body[:first_name],
      lastname: body[:last_name],
      username: body[:username],
      phone: body[:phone],
      company: body[:company_name],
      email: body[:email]
    }
  end

  def create_activity(user, request, product)
    user
      .activities
      .where(loggable_id: product.id, loggable_type: 'Product', ip_address: request.remote_ip)
      .first_or_create.tap do |activity|
        activity&.clicks_count = activity&.clicks_count + 1
        activity.save
      end
  end

  def delete_from_onelogin(user)
    return if user.onelogin_id.blank? || !exists?(email: user.email)

    @delete_user_response = delete_user(user_id: user.onelogin_id)
    return unless @delete_user_response.valid?

    user.update_attribute(:onelogin_id, nil)
  end
end
