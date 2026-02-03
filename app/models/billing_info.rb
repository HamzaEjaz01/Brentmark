# frozen_string_literal: true

class BillingInfo < ApplicationRecord
  blind_index :address, :city, :state, :zip_code, :country
  has_encrypted :address, :city, :state, :zip_code, :country, type: :string

  include UsInformationConcern

  belongs_to :user
  belongs_to :user_card, optional: true

  validates :city,
                   format: {
                     with: CITY_VALIDATOR_REGEX,
                     message: 'can only contain letters.'
                   }, allow_blank: true
  validates :state,
            inclusion: {
              in: proc { fetch_us_information('state_name') },
              message: '%<value>s is not a valid state'
            }, allow_blank: true
  validates :zip_code,
            inclusion: {
              in: proc { fetch_us_zip_codes },
              message: '%<value>s is not a valid zip code'
            }, allow_blank: true

  after_initialize :set_defaults

  def set_defaults
    self.country ||= 'United States (US)' if new_record?
  end
end
