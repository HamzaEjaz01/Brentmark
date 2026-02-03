# frozen_string_literal: true

class CartsController < ApplicationController
  before_action(only: %i[update_line_item_quantity]) { flash.clear }
  before_action :validate_quantity, only: %i[update_line_item_quantity]
  before_action :valid_request_format, only: %i[add_to_cart remove_from_cart update_line_item_quantity]
  before_action :add_product, only: %i[add_membership_to_cart add_to_cart]

  rescue_from ExceptionHandler::ServiceError, with: :service_error

  def add_to_cart; end

  def add_membership_to_cart
    redirect_to checkout_index_path(from_curator: from_curator?)
  end

  def remove_from_cart
    line_item_service.remove_line_item(params[:id], current_cart)
    reload_cart!
    return if current_line_items.present?

    redirect_path = params[:page] == 'show_cart' ? cart_path : checkout_index_path
    render(js: "window.location = '#{redirect_path}'") && return
  end

  def update_line_item_quantity
    @product = Product.find(params[:product_id])
    check_quantity_for_publication_or_media

    if product_line_item(params[:product_id]).present?
      line_item_service.update_cart_line_item_quantity(params[:product_id], params[:cart_id], @quantity)
    else
      add_product_to_cart(params[:product_id], @quantity)
    end

    reload_cart!
    @product_line_item = product_line_item(params[:product_id])
  end

  def show; end

  def reset
    current_cart.update(coupon_code_id: nil)
    current_cart.line_items.update_all(coupon_code_id: nil)
    redirect_to checkout_index_path
  end

  private

  def line_item_service
    @line_item_service ||= LineItemService.new
  end

  def add_product_to_cart(product_id, quantity = nil)
    new_cart unless current_cart

    line_item_service.add_line_items(product_id, current_user&.id, current_cart, quantity, params[:price])
  end

  def product_line_item(product_id)
    current_line_items.find { |line_item| line_item.product_id == product_id.to_i }
  end

  def service_error(error = nil)
    flash.now[:alert] = error.message
    render 'shared/flash_messages'
  end

  def validate_quantity
    @quantity = params[:quantity].to_i

    raise ExceptionHandler::ServiceError, 'Please choose a positive quantity.' unless @quantity.positive?
  end

  def check_quantity_for_publication_or_media
    return unless @product.publication? || @product.media?

    raise ExceptionHandler::ServiceError, "Only 1 #{@product.product_type} can be purchased." if @quantity > 1
  end

  def valid_request_format
    redirect_to products_path, alert: 'The requested action format is not supported.' and return if request.format.html?
  end

  def add_product
    @product = Product.find(params[:product_id])

    if product_line_item(params[:product_id]).present? && ( @product.publication? || @product.media? )
      raise ExceptionHandler::ServiceError, "#{@product.product_type.titleize} product can only have 1 quantity."
    end

    @response = add_product_to_cart(params[:product_id])
    return unless @response.valid?

    reload_cart!
    @product_line_item = product_line_item(params[:product_id])
  end
end
