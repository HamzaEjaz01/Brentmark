# frozen_string_literal: true

class UserCard < ApplicationRecord
  blind_index :external_card_id, :card_type, :card_last4, :card_exp_month, :card_exp_year
  has_encrypted :card_type, :card_last4, :external_card_id, type: :string
  has_encrypted :card_exp_month, :card_exp_year, type: :integer

  attr_accessor :card_number, :cvc

  belongs_to :user

  validates :card_number, presence: true, length: { minimum: 14 }, card_number: true, allow_blank: true
  validates :card_exp_month, presence: true
  validates :card_exp_year, presence: true
  validates :cvc, presence: true, length: { minimum: 3 }, allow_blank: true

  after_destroy :destroy_card_from_qb

  def destroy_card_from_qb
    Quickbooks::Payments::Card.new(user: user).delete_card(external_card_id)
  rescue StandardError => e
    Rails.logger.error e.message
  end

  def not_expired?
    current_time = Time.zone.now
    return false if card_exp_year.to_i < current_time.year
    return true if card_exp_year.to_i > current_time.year

    card_exp_month.to_i >= current_time.month
  end
end
