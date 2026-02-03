# frozen_string_literal: true
BASE_URL = '/wp-json/curator/v1'

module Membership
  class BaseService < ApplicationService
    attr_accessor :user

    include HTTParty

    def initialize(user:)
      @user = user
    end

    def register_user
      response = HTTParty.post(MEMBERSHIP_SITE_URL + BASE_URL + '/register_user',body: signup_request_body, basic_auth: basic_auth, verify: false)
      response = encrypt_user_password if response.success?

      response
    end

    def private_section_url
      user.reload

      if user.membership_site_password.blank?
        response = encrypt_user_password
        return unless response.success?
      end

      MEMBERSHIP_SITE_URL + "?user_email=#{user.email.gsub('+', '%2B')}&password=#{user.membership_site_password}"
    end

    def signup_request_body
      {
        "first_name": user.first_name,
        "last_name": user.last_name,
        "email": user.email,
        "password": 'Creativefaze63#'
      }
    end

    def basic_auth
      {
        username: MEMBERSHIP_BASIC_AUTH_USERNAME,
        password: MEMBERSHIP_BASIC_AUTH_PASSWORD
      }
    end

    def encrypt_user_password
      response = HTTParty.post(MEMBERSHIP_SITE_URL + BASE_URL + '/cipher_password', body: { 'user_email': user.email, "password": user.encrypted_password }, basic_auth: basic_auth, verify: false)
      user.set_membership_site_password(response.parsed_response) if response.success?

      response
    end

    def user_exists?
      HTTParty.post(MEMBERSHIP_SITE_URL + BASE_URL + '/check_user', body: { email: user.email }, basic_auth: basic_auth, verify: false)
    end
  end
end
