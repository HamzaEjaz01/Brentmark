# frozen_string_literal: true

class Note < ApplicationRecord
  belongs_to :creator, class_name: 'User', foreign_key: 'creator_id', inverse_of: :notes
  belongs_to :notable, polymorphic: true

  validates :content, presence: true
end
