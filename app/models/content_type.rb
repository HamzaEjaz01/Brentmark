# frozen_string_literal: true
class ContentType < ApplicationRecord
  belongs_to :product

  validates :title, presence: true
end
