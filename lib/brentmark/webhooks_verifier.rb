# frozen_string_literal: true

class WebhooksVerifier
  class << self
    def verify_webhook(data, hmac_header, verification_token)
      begin
        digest  = OpenSSL::Digest.new('sha256')
        calculated_hmac = Base64.encode64(OpenSSL::HMAC.digest(digest, verification_token, data)).strip
        calculated_hmac == hmac_header
      rescue StandardError => e
        Rails.logger.error e.message
      end
    end
  end
end
