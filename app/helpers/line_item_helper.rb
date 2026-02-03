# frozen_string_literal: true

module LineItemHelper
  def resource_name
    :line_item
  end

  def line_item_text(line_item)
    coupon = line_item.coupon_code
    line_item_text = product_name_with_type(line_item.product)
    line_item_text +=
      " <br>(Additional $#{round_off_price(line_item.discount_price)}
      discount on more than #{line_item.discount_price_quantity}
      purchases)" if line_item.discount_price.present? && line_item.discount_price_quantity.present?

    if coupon.present? && line_item.product_id.in?(coupon.product_ids)
      line_item_text +=
        " <br>(Coupon Code Applied of #{coupon.discount_value}#{coupon.percentage? ? '%' : 'USD'})"
    end

    line_item_text
  end

  def line_item_total_quantity_price(line_item)
    LineItemService.new.quantity_wise_price(line_item: line_item)
  end

  def product_line_item(product_id)
    current_line_items.find { |line_item| line_item.product_id == product_id }
  end
end
