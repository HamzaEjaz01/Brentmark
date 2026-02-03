# frozen_string_literal: true

module Onelogin
  class BaseService < ApplicationService
    def onelogin_client
      @onelogin_client ||= OneLogin::Api::Client.new(
        client_id: ONELOGIN_CLIENT_ID,
        client_secret: ONELOGIN_CLIENT_SECRET,
        region: 'us'
      )
    end

    def onelogin_response(data:, status: nil)
      response = { data: data }
      response.merge!(status: status) if status.present?

      ResponseService.new(response)
    end

    def error_response
      onelogin_response(data: onelogin_client.error_description, status: onelogin_client.error)
    end
  end
end