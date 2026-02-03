class NotificationEmail < ApplicationRecord
  blind_index :email_address
  has_encrypted :email_address, type: :string

  belongs_to :user

  validates :email_address, presence: true
end
