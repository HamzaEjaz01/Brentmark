# frozen_string_literal: true

class CartService
  attr_reader :cart, :user

  def initialize(cart: nil, user: nil, cart_id: nil)
    @cart = cart.blank? && user.present? ? user.cart : cart
    @cart ||= Cart.find_by(id: cart_id)
    @user = user
  end

  def associate_cart_with_user(cookie_cart_id:)
    cookie_cart = Cart.find_by(id: cookie_cart_id)
    return unless cookie_cart

    user_cart = user.cart
    line_items = cookie_cart.pending_line_items
    current_time = Time.current
    if user_cart.present?
      merge_cart_with_user_cart(cookie_cart, user_cart, current_time)
    else
      cookie_cart.update(user_id: user.id)
      line_items.update_all(user_id: user.id, updated_at: current_time)
    end
  end

  def assign_coupon_to_cart(coupon_code: nil, code: nil)
    return unless cart

    CouponService.new(coupon_code: coupon_code, code: code, cart: cart).valid_code? unless coupon_code
    coupon_code ||= CouponCode.find_by(code: code) if code
    return unless coupon_code

    cart.update(coupon_code: coupon_code)
    assign_coupon_to_line_items(coupon_code)

    cart
  end

  def mark_cart_as_paid(user_id:)
    cart.pending_line_items.update(status: LineItem.statuses[:paid])

    if cart.coupon_code
      coupon_code = UserCouponCode.find_or_create_by(user_id: user_id, coupon_code_id: cart.coupon_code_id)
      coupon_code.update(redeemed_times: coupon_code.redeemed_times.to_i + 1)
    end
    cart.update(coupon_code: nil)
    cart.reload
  end

  def product_price_for_user(product:, user_id:)
    pending_product_ids = cart.pending_line_items.pluck(:product_id)
    if pending_product_ids.include? product['id'].to_i

      return [
        product['discount_price'].present? ? product.price - product['discount_price'] : product.price,
        product['discount_price']
      ]
    end

    UserProductVersionService.new.product_price_for_user(product: product, user_id: user_id)
  end

  def associate_pending_line_items(payment_id)
    cart.pending_line_items.update_all(payment_id: payment_id)
  end

  private

  def merge_cart_with_user_cart(cookie_cart, user_cart, current_time)
    pending_product_ids = user_cart.pending_line_items.pluck(:product_id)
    line_items = cookie_cart.line_items.where.not(product_id: pending_product_ids)
    line_items.update_all(user_id: user.id, updated_at: current_time, cart_id: user_cart.id)

    cookie_cart.destroy
  end

  def assign_coupon_to_line_items(coupon_code)
    line_items =
      LineItem
      .pending
      .joins('INNER JOIN coupon_code_products ON coupon_code_products.product_id = line_items.product_id')
      .where('coupon_code_products.coupon_code_id = ?', coupon_code.id).where(cart_id: cart.id)

    line_items.update_all(coupon_code_id: coupon_code.id)
    line_items.each { |line_item| line_item.assign_coupon_discount(coupon_code) }
  end
end
