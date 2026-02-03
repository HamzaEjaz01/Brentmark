# frozen_string_literal: true

class Activity < ApplicationRecord
  blind_index :ip_address
  has_encrypted :ip_address, type: :string

  belongs_to :user
  belongs_to :loggable, polymorphic: true
end
