# frozen_string_literal: true

module Onelogin
  class SsoService < BaseService
    def register_user(params: {})
      created_user = onelogin_client.create_user(params)
      return onelogin_response(data: created_user) if created_user.present?

      error_response
    end

    def assign_password(user_id:, password:)
      response = onelogin_client.set_password_using_clear_text(user_id, password, password)
      return onelogin_response(data: response) if response.present?

      error_response
    end

    def generate_session_token(email:, password:)
      session_login_token_params = {
        'username_or_email' => email,
        'password' => password,
        'subdomain' => ONELOGIN_SUBDOMAIN
      }

      session_token_data =
        onelogin_client.create_session_login_token(session_login_token_params, ONELOGIN_REDIRECT_BASE_URL)
      return onelogin_response(data: session_token_data) if session_token_data.present?

      error_response
    end

    def log_out(user_id:)
      result = onelogin_client.log_user_out(user_id)
      return onelogin_response(data: result) if result.present?

      error_response
    end

    def account_update(user_id, params)
      updated_user = onelogin_client.update_user(user_id, params)
      return onelogin_response(data: updated_user) if updated_user.present?

      error_response
    end

    def destroy_user(user_id:)
      response = onelogin_client.delete_user(user_id)
      return onelogin_response(data: response) if response.present?

      error_response
    end

    def find_user(params:)
      response = onelogin_client.get_users(params)
      return onelogin_response(data: response) if response.present?

      error_response
    end

    def find_role(link_host:)
      roles = onelogin_client.get_roles.to_a

      if roles.present?
        role = roles.select { |this_role| this_role.name == link_host }.first
        return role.present? ? onelogin_response(data: role) : onelogin_response(data: nil, status: :not_found)
      end

      error_response
    end

    def assign_role(user_id:, role_id:)
      response = onelogin_client.assign_role_to_user(user_id, [role_id])
      return onelogin_response(data: response) if response.present?

      error_response
    end

    def update_email(email:, user_id:)
      response = onelogin_client.update_user(user_id, email: email)
      return onelogin_response(data: response) if response.present?

      error_response
    end

    def fetch_user_roles(user_id:)
      response = onelogin_client.get_user_roles(user_id)
      return onelogin_response(data: response) if response.present?

      error_response
    end

    def user_has_role?(user_id:, role_id:)
      response = fetch_user_roles(user_id: user_id)
      return onelogin_response(data: { has_role: response.data&.include?(role_id) }) if response.present?

      error_response
    end
  end
end
