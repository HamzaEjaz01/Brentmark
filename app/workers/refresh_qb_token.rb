# frozen_string_literal: true

class RefreshQbToken
  include Sidekiq::Worker
  def perform
    qb_credentials = QbCredential.first
    Quickbooks::Payments::Authenticator.new.generate_new_token(qb_credentials)
  end
end
