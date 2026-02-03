# frozen_string_literal: true

class Payment < ApplicationRecord
  blind_index :external_invoice_id, :external_charge_id, :card_last4, :qb_invoice_link
  has_encrypted :external_invoice_id, :external_charge_id, :card_last4
  has_encrypted :qb_invoice_link

  belongs_to :coupon_code, optional: true
  belongs_to :cart
  belongs_to :user
  has_many :line_items, dependent: :restrict_with_exception
  has_many :user_product_versions, dependent: :restrict_with_exception

  enum status: { automated: 0, manual: 1 }

  def self.export_csv_columns
    %w[]
  end

  def send_email_invoice?
    versions = user_product_versions.includes(:product)
    membership_product = portal_product = false
    versions.each do |version|
      break if membership_product && portal_product

      if version.product.membership?
        membership_product = true
      else
        portal_product = true
      end
    end
    if membership_product && portal_product
      return user.curator_product_email || user.portal_product_email
    elsif membership_product
      user.curator_product_email
    else
      user.portal_product_email
    end
  end
end
