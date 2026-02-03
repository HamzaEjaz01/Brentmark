class Signature < ApplicationRecord
  has_many :notifications

  validates :body, :footer, presence: true

  enum signature_type: {
    brentmark: 0,
    curator: 1,
    both: 2
  }

  DisplayValues = Struct.new(:display_value, :actual_value)

  SIGNATURE_TYPE_COLLECTION ||=
  signature_types.collect { |key, value| DisplayValues.new(key.titleize, key) }

  def curator?
    signature_type == :curator.to_s
  end
end
