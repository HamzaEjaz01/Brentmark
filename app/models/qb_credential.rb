# frozen_string_literal: true

class QbCredential < ApplicationRecord
  blind_index :access_token, :refresh_token
  has_encrypted :access_token, :refresh_token
end
