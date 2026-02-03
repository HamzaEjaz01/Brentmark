# frozen_string_literal: true

module Membership
  class MembershipManagmentService < BaseService
    def find_or_create_member
      response = user_exists?

      return register_user unless response.success?

      response
    end

    def logout
      if ENV['SSL_DISABLED'].to_s == "true"
        HTTParty.post(MEMBERSHIP_SITE_URL + BASE_URL + '/logout',
          body: { email: user.email } )
      end
    end
  end
end
