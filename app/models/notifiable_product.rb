# frozen_string_literal: true

class NotifiableProduct < ApplicationRecord
  belongs_to :product
  belongs_to :notifiable, polymorphic: true
end
