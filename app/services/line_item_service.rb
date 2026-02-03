# frozen_string_literal: true

class LineItemService
  include ApplicationHelper

  def add_line_items(product_id, _user_id, cart, quantity = nil, price)
    return if product_id.blank? || cart.blank?

    product = Product.includes(:product_versions).find_by(id: product_id)
    return nil unless product

    line_item = LineItem.find_by(product_id: product_id, status: LineItem.statuses[:pending], cart_id: cart.id)
    if line_item.blank?
    line_item = LineItem.create(
      cart_id: cart.id, product_id: product.id, status: LineItem.statuses[:pending],
                       product_version_id: product.fetch_latest_version&.id, unit_price: product&.renewal_price, on_boarding_price: product&.on_boarding_price)

    end
    assign_coupon_to_line_item(cart, line_item)

    return response_service(line_item.update(quantity: quantity)) if quantity

    response_service(line_item.increment!(:quantity))
  end

  def remove_line_item(product_id, cart)
    LineItem.destroy_by(product_id: product_id, status: LineItem.statuses[:pending], cart_id: cart.id)
  end

  def update_cart_line_item_quantity(product_id, cart_id, quantity)
    line_item = LineItem.find_by(product_id: product_id, status: LineItem.statuses[:pending], cart_id: cart_id)
    if quantity < 1
      return response_service('Quantity for a single product cannot be less than 1.', :bad_request)
    end

    result = line_item&.update(quantity: quantity)
    response_service(result)
  end

  def renew_line_item(line_item:, payment:)
    user_product_version = UserProductVersion.find_by(line_item_id: line_item.id)
    dup_line_item = line_item.dup
    dup_line_item.payment_id = payment.id
    dup_line_item.user_id = payment.user_id
    dup_line_item.quantity = 1
    dup_line_item.coupon_code_id = ''
    dup_line_item.coupon_discount = 0

    if dup_line_item.save!
      user_product_version.update(line_item_id: dup_line_item.id)
      return dup_line_item
    end

    raise ExceptionHandler::ServiceError, dup_line_item.errors.full_messages.join(', ')
  end

  def bulk_renew_line_items(line_items:, payment:)
    dup_line_item = line_items.first
    grouped_line_items = line_items.group_by { |line_item| [line_item.product_id] }

    ActiveRecord::Base.transaction do
      dup_line_items = grouped_line_items.each do |collection_info, collection|
        user_product_versions = UserProductVersion.where(line_item_id: collection.pluck(:id))
        dup_line_item = collection.first.dup
        dup_line_item.payment_id = payment.id
        dup_line_item.user_id = payment.user_id
        dup_line_item.quantity = collection.length
        dup_line_item.coupon_code_id = ''
        dup_line_item.coupon_discount = 0
        if dup_line_item.save!
          user_product_versions.update_all(line_item_id: dup_line_item.id)
        end
      end

      return dup_line_items
    end

    raise ExceptionHandler::ServiceError, dup_line_item.errors.full_messages.join(', ')
  end

  def line_item_discount_text(payment_line_item)
    product = payment_line_item.product

    if payment_line_item.discount_price.blank? || payment_line_item.discount_price_quantity.blank?
      return product_name_with_type(product)
    end

    product_name_with_type(product) + " ($#{round_off_price(payment_line_item.discount_price)} discount)"
  end

  def product_name_with_type(product)
    "#{product.title} (#{product.product_type.titleize})"
  end

  def quantity_wise_price(apply_coupon = false, controller: nil, line_item: nil)
    return if line_item.blank?

    is_discounted_product = discounted_product?(line_item)
    final_price = if line_item.quantity == 1 && is_discounted_product
                    controller == 'renew' ? line_item.product_renewal_price : line_item.discounted_price
                  else
                    calculate_final_price(line_item, is_discounted_product, controller)
                  end

    final_price = apply_coupon_code(line_item, final_price) if apply_coupon
    final_price
  end

  private

  def new_line_item_for_cart(product_id, user_id, cart)
    product = Product.find_by(id: product_id)
    price, discount_price =
      CartService.new(cart: cart).product_price_for_user(product: product, user_id: user_id)

    product_version = ProductVersion.where(product_id: product['id']).last
    {
      product_version_id: product_version&.id, product_id: product['id'], price: price,
      unit_price: product['renewal_price'], sales_price: product['sales_price'],
      discount_price: discount_price, user_id: user_id,
      cart_id: cart.id, created_at: current_time, updated_at: current_time
    }
  end

  def current_time
    @current_time ||= Time.zone.now
  end

  def response_service(data, status = :ok)
    @response_service ||= ResponseService.new(data: data, status: status)
  end

  def discounted_product?(line_item)
    UserProductVersionService.new.user_owns_product?(product_id: line_item.product_id, user_id: line_item.user_id)
  end

  def calculate_final_price(line_item, is_discounted_product, controller)
    line_item_price = controller == 'renew' ? line_item.product_renewal_price : line_item.product_price
    return line_item_price * line_item.quantity if line_item.discount_price_quantity.blank?

    discount_price_quantity = line_item.discount_price_quantity
    if line_item.quantity > discount_price_quantity && !is_discounted_product
      total_discount = (line_item.discounted_price * (line_item.quantity - discount_price_quantity))
      not_discount_quantity =
      line_item_price * (line_item.quantity - (line_item.quantity - discount_price_quantity))

      return total_discount + not_discount_quantity
    end

    if line_item.quantity > discount_price_quantity && is_discounted_product
      return (line_item.discounted_price * line_item.quantity)
    end

    line_item_price * line_item.quantity
  end

  def apply_coupon_code(line_item, price)
    coupon = line_item.coupon_code
    return price if coupon.blank? || coupon.product_ids.exclude?(line_item.product_id)

    if coupon.percentage?
      price -= coupon.discount_value.percent_of(price).round(2)
    elsif coupon.cash?
      price -= coupon.discount_value
    end

    price
  end

  def assign_coupon_to_line_item(cart, line_item)
    return if cart.coupon_code.blank?
    return if cart.coupon_code.product_ids.exclude?(line_item.product_id)

    line_item.assign_coupon_code(cart)
  end

  def create_line_item(cart, product, price)
    unit_price = product.renewal_price
    purchase_price = product.on_boarding_price

    if product.membership?
      unit_price = price
    end

    line_item = LineItem.create(
      cart_id: cart.id, product_id: product.id, status: LineItem.statuses[:pending],
                       product_version_id: product.fetch_latest_version&.id, unit_price: unit_price , on_boarding_price: purchase_price)

  end
end
