# frozen_string_literal: true

class Category < ApplicationRecord
  include BaseCategory

  DEFAULT_LIST = %w[estate_planning financial_planning retirement_planning].freeze

  has_many :products, dependent: :destroy
end
