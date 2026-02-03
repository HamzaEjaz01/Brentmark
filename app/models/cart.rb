# frozen_string_literal: true

class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :line_items, dependent: :destroy, inverse_of: :cart
  has_many :pending_line_items, -> { where(status: 'pending') },
           class_name: 'LineItem', dependent: :destroy, inverse_of: :cart
  has_many :products, through: :line_items
  belongs_to :coupon_code, optional: true
  has_many :payments, dependent: :destroy

  def total_price(with_discount = true)
    sum = pending_line_items.sum do |pending_line_item|
      LineItemService
        .new.quantity_wise_price(with_discount, line_item: pending_line_item).to_f
    end

    sum
  end
end
