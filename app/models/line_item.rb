# frozen_string_literal: true

class LineItem < ApplicationRecord
  enum status: { pending: 0, paid: 1 }

  belongs_to :user, optional: true
  belongs_to :product
  belongs_to :product_version, optional: true
  belongs_to :cart
  belongs_to :payment, optional: true
  belongs_to :coupon_code, optional: true

  has_many :user_product_versions, dependent: :destroy

  delegate :title, to: :product, allow_nil: true, prefix: true
  delegate :image, to: :product, allow_nil: true, prefix: true
  delegate :sales_price, to: :product, allow_nil: true
  delegate :discount_price, to: :product, allow_nil: true
  delegate :discounted_price, to: :product, allow_nil: true
  delegate :price, to: :product, allow_nil: true, prefix: true
  delegate :renewal_price, to: :product, allow_nil: true, prefix: true
  delegate :on_sale?, to: :product, allow_nil: true
  delegate :discount_price_quantity, to: :product, allow_nil: true

  def self.export_csv_columns
    %w[]
  end

  def assign_coupon_discount(coupon)
    return if coupon.blank?

    price = product_price
    if coupon.percentage?
      price -= coupon.discount_value.percent_of(price).round(2)
    elsif coupon.cash?
      price -= coupon.discount_value
    end

    update(coupon_discount: price)
  end

  def assign_coupon_code(cart)
    update(coupon_code_id: cart.coupon_code_id)
    assign_coupon_discount(cart.coupon_code)
  end

  def product_title_with_type
    "#{product.title} (#{product.product_type.titleize})"
  end
end
