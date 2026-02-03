# frozen_string_literal: true

module CartConcern
  extend ActiveSupport::Concern

  included do
    helper_method :show_cart_item_count
    helper_method :cart_items_total_label
    helper_method :current_line_items
    helper_method :current_cart_products
    helper_method :current_cart_product_ids
    helper_method :cart_line_items_count
    helper_method :current_cart
  end

  def after_sign_up_cart_handler(user, cart_id)
    CartService.new(user: user).associate_cart_with_user(cookie_cart_id: cart_id)
    remove_cart_cookies
  end

  def show_cart_item_count
    size = cart_line_items_count

    size if size.positive?
  end

  def cart_items_total_label
    items_count = cart_line_items_count
    return 'Cart' unless items_count.positive?

    items_count.to_s + ' ITEM(S) - $' + helpers.round_off_price(current_cart.total_price(false))
  end

  def cart_line_items_count
    current_line_items.map(&:quantity).compact.inject(:+).to_i
  end

  def current_cart
    @current_cart ||=
      if current_user.present?
        Cart.includes(pending_line_items: :product).find_by(user_id: current_user.id)
      elsif cookies[:cart]
        Cart.includes(pending_line_items: :product).find_by(id: cookies[:cart])
      end
  end

  def current_line_items
    @current_line_items ||= current_cart&.pending_line_items || []
  end

  def current_cart_product_ids
    @current_cart_product_ids ||= current_line_items&.map(&:product_id)&.uniq || []
  end

  def current_cart_products
    @current_cart_products ||= Product.where(id: current_cart_product_ids) || []
  end

  def new_cart
    @current_cart =
      if current_user.present?
        Cart.find_or_create_by(user_id: current_user.id)
      else
        cart = Cart.create
        cookies[:cart] = { value: cart.id, expires: 1.year.from_now.utc }
        cart
      end
    reload_cart!
  end

  def reload_cart!
    return unless current_cart

    current_cart.reload
    @current_line_items = current_cart.pending_line_items
    @current_cart_product_ids = current_line_items.map(&:product_id).uniq
    @current_cart_products = Product.where(id: current_cart_product_ids)
  end

  def remove_cart_cookies
    cookies.delete :cart
  end
end
